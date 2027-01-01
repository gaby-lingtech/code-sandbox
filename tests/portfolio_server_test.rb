require "minitest/autorun"
require_relative "../portfolio/server"

class PortfolioServerTest < Minitest::Test
  def exercise
    {
      "id" => "sample-1",
      "title" => "Práctica | Ruby",
      "url" => "https://example.com/exercise",
      "tools" => ["Ruby"],
      "languages" => ["Ruby"],
      "skills" => ["Persistencia local"]
    }
  end

  def test_validates_exercise_fields_and_http_links
    assert ExerciseLog.valid_exercise?(exercise)
    refute ExerciseLog.valid_exercise?(exercise.merge("url" => "javascript:alert(1)"))
    refute ExerciseLog.valid_exercise?(exercise.merge("skills" => []))
    refute ExerciseLog.valid_exercise?(exercise.merge("id" => "../README.md"))
  end

  def test_renders_both_readme_tables_in_order_and_escapes_cell_delimiters
    readme = File.read(ExerciseLog::README_FILE)
    rendered = ExerciseLog.render_readme(readme, [exercise])

    assert_includes rendered, "| 1 | [Práctica \\| Ruby](https://example.com/exercise) | Ruby | Ruby | Persistencia local |"
    assert_equal 2, rendered.scan("Práctica \\| Ruby").length
    assert_equal 1, rendered.scan("<!-- EXERCISES_EN:START -->").length
    assert_equal 1, rendered.scan("<!-- EXERCISES_ES:START -->").length
  end

  def test_rejects_readme_without_both_table_markers
    assert_raises(RuntimeError) { ExerciseLog.render_readme("No portfolio tables", []) }
  end
end
