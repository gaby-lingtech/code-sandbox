require "json"
require "uri"
require "socket"
require "securerandom"

module ExerciseLog
  ROOT = File.expand_path("..", __dir__)
  PORTFOLIO = File.join(ROOT, "portfolio")
  DATA_FILE = File.join(PORTFOLIO, "exercises.json")
  README_FILE = File.join(ROOT, "README.md")
  MAX_BODY_SIZE = 1_000_000
  MUTEX = Mutex.new
  MIME_TYPES = {
    ".css" => "text/css; charset=utf-8",
    ".html" => "text/html; charset=utf-8",
    ".js" => "text/javascript; charset=utf-8",
    ".json" => "application/json; charset=utf-8",
    ".mjs" => "text/javascript; charset=utf-8",
    ".svg" => "image/svg+xml"
  }.freeze

  module_function

  def load_exercises
    value = JSON.parse(File.read(DATA_FILE))
    raise "El archivo de ejercicios debe contener una lista." unless value.is_a?(Array)
    raise "El archivo de ejercicios contiene registros inválidos." unless value.all? { |item| valid_exercise?(item) }

    ids = value.map { |item| item["id"] }
    raise "El archivo de ejercicios contiene IDs duplicados." unless ids.uniq.length == ids.length

    value
  end

  def valid_exercise?(value)
    return false unless value.is_a?(Hash)
    return false unless value["id"].is_a?(String) && value["id"].match?(/\A[a-zA-Z0-9_-]{1,80}\z/)
    return false unless value["title"].is_a?(String) && value["title"].strip.length.between?(1, 120)
    return false unless normalize_url(value["url"])

    %w[tools languages skills].all? do |key|
      list = value[key]
      list.is_a?(Array) && !list.empty? &&
        list.all? { |entry| entry.is_a?(String) && entry.strip.length.between?(1, 240) }
    end
  end

  def normalize_url(value)
    return unless value.is_a?(String) && value.length <= 2_000

    candidate = value.match?(%r{\Ahttps?://}i) ? value : "https://#{value}"
    uri = URI.parse(candidate)
    return unless %w[http https].include?(uri.scheme&.downcase)
    return if uri.host.nil? || uri.userinfo

    uri.to_s
  rescue URI::InvalidURIError
    nil
  end

  def markdown_cell(value)
    value.to_s.gsub("\\", "\\\\").gsub("|", "\\|").gsub(/\r?\n/, " ")
  end

  def exercise_row(exercise, priority)
    title = markdown_cell(exercise.fetch("title"))
    url = normalize_url(exercise.fetch("url")).gsub("(", "%28").gsub(")", "%29")
    columns = [
      priority,
      "[#{title}](#{url})",
      markdown_cell(exercise.fetch("tools").join(", ")),
      markdown_cell(exercise.fetch("languages").join(", ")),
      markdown_cell(exercise.fetch("skills").join(", "))
    ]
    "| #{columns.join(" | ")} |"
  end

  def render_readme(readme, exercises)
    {
      "EXERCISES_EN" => [
        "| Priority | Exercise | Tools and technologies | Languages | Skills learned |",
        "| --- | --- | --- | --- | --- |",
        *exercises.each_with_index.map { |exercise, index| exercise_row(exercise, index + 1) }
      ],
      "EXERCISES_ES" => [
        "| Prioridad | Ejercicio | Herramientas y tecnologías | Lenguajes | Habilidades aprendidas |",
        "| --- | --- | --- | --- | --- |",
        *exercises.each_with_index.map { |exercise, index| exercise_row(exercise, index + 1) }
      ]
    }.reduce(readme) do |result, (section, rows)|
      pattern = /(<!-- #{section}:START -->\n).*?(\n<!-- #{section}:END -->)/m
      count = result.scan(pattern).length
      raise "No se encontraron los marcadores #{section} en README.md." unless count == 1

      result.gsub(pattern) do
        match = Regexp.last_match
        "#{match[1]}#{rows.join("\n")}#{match[2]}"
      end
    end
  end

  def atomic_write(path, content)
    temp = "#{path}.#{Process.pid}.#{SecureRandom.hex(6)}.tmp"
    File.open(temp, "wb", 0o644) do |file|
      file.write(content)
      file.flush
      file.fsync
    end
    File.rename(temp, path)
  ensure
    File.delete(temp) if temp && File.exist?(temp)
  end

  def save_exercises(exercises)
    raise "La bitácora contiene ejercicios inválidos." unless exercises.is_a?(Array) && exercises.all? { |item| valid_exercise?(item) }
    ids = exercises.map { |item| item["id"] }
    raise "Los IDs de ejercicios deben ser únicos." unless ids.uniq.length == ids.length

    readme = render_readme(File.read(README_FILE), exercises)
    atomic_write(DATA_FILE, "#{JSON.pretty_generate(exercises)}\n")
    atomic_write(README_FILE, readme)
    exercises
  end

  def response(client, status, body, content_type = "application/json; charset=utf-8")
    reason = { 200 => "OK", 201 => "Created", 400 => "Bad Request", 403 => "Forbidden",
               404 => "Not Found", 405 => "Method Not Allowed", 413 => "Payload Too Large",
               500 => "Internal Server Error" }.fetch(status)
    client.write("HTTP/1.1 #{status} #{reason}\r\n")
    client.write("Content-Type: #{content_type}\r\n")
    client.write("Content-Length: #{body.bytesize}\r\n")
    client.write("Connection: close\r\n")
    client.write("X-Content-Type-Options: nosniff\r\n")
    client.write("Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self'; connect-src 'self'; img-src 'self' data:; base-uri 'none'; form-action 'self'; frame-ancestors 'none'\r\n")
    client.write("\r\n")
    client.write(body)
  end

  def json_response(client, status, value)
    response(client, status, JSON.generate(value))
  end

  def read_request(client)
    request_line = client.gets("\r\n")
    return unless request_line

    method, target, = request_line.strip.split(" ", 3)
    headers = {}
    while (line = client.gets("\r\n")) && line != "\r\n"
      key, value = line.split(":", 2)
      headers[key.downcase] = value.to_s.strip if key && value
    end

    length = Integer(headers.fetch("content-length", "0"), 10)
    raise ArgumentError, "Request body too large" if length > MAX_BODY_SIZE

    body = client.read(length).to_s
    [method, target, headers, body]
  end

  def handle(client, method, target, headers, body)
    uri = URI.parse(target)
    path = URI::DEFAULT_PARSER.unescape(uri.path)
    if method != "GET" && !same_origin?(headers)
      return json_response(client, 403, { error: "La solicitud debe provenir de esta aplicación local." })
    end

    case [method, path]
    when ["GET", "/api/exercises"]
      return json_response(client, 200, load_exercises)
    when ["POST", "/api/exercises"]
      input = JSON.parse(body)
      input["url"] = normalize_url(input["url"]) if input.is_a?(Hash)
      unless valid_exercise?(input)
        return json_response(client, 400, { error: "El ejercicio tiene datos inválidos." })
      end

      exercises = MUTEX.synchronize do
        current = load_exercises
        return json_response(client, 409, { error: "Ya existe un ejercicio con ese ID." }) if current.any? { |item| item["id"] == input["id"] }

        save_exercises(current + [input])
      end
      return json_response(client, 201, exercises)
    end

    if method == "DELETE" && path.start_with?("/api/exercises/")
      id = path.delete_prefix("/api/exercises/")
      exercises = MUTEX.synchronize do
        current = load_exercises
        next nil unless current.any? { |item| item["id"] == id }

        save_exercises(current.reject { |item| item["id"] == id })
      end
      return json_response(client, 404, { error: "No se encontró ese ejercicio." }) unless exercises

      return json_response(client, 200, exercises)
    end

    return json_response(client, 405, { error: "Método no permitido." }) unless method == "GET"
    serve_static(client, path)
  rescue JSON::ParserError, ArgumentError => error
    status = error.message == "Request body too large" ? 413 : 400
    json_response(client, status, { error: "Solicitud inválida." })
  rescue StandardError => error
    warn "Error en la bitácora: #{error.class}: #{error.message}"
    json_response(client, 500, { error: "No se pudo completar la operación en el repositorio." })
  end

  def same_origin?(headers)
    host = headers["host"]
    return false unless host == "127.0.0.1:4567" || host == "localhost:4567"

    origin = headers["origin"]
    origin.nil? || origin == "http://#{host}"
  end

  def serve_static(client, path)
    path = "/index.html" if path == "/"
    candidate = File.expand_path(path.delete_prefix("/"), PORTFOLIO)
    unless candidate.start_with?("#{PORTFOLIO}/") && File.file?(candidate)
      return json_response(client, 404, { error: "No se encontró el archivo." })
    end

    response(client, 200, File.binread(candidate), MIME_TYPES.fetch(File.extname(candidate), "application/octet-stream"))
  end

  def start
    load_exercises
    MUTEX.synchronize { save_exercises(load_exercises) }
    server = TCPServer.new("127.0.0.1", 4567)
    puts "Bitácora local: http://127.0.0.1:4567 (detén el servidor con Ctrl+C)"

    loop do
      client = server.accept
      Thread.new(client) do |connection|
        begin
          request = read_request(connection)
          handle(connection, *request) if request
        rescue StandardError => error
          warn "Solicitud HTTP inválida: #{error.class}: #{error.message}"
          json_response(connection, 400, { error: "Solicitud inválida." })
        ensure
          connection.close
        end
      end
    end
  ensure
    server&.close
  end
end

ExerciseLog.start if $PROGRAM_NAME == __FILE__
