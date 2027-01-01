import { isExercise, normalizeUrl, splitItems } from './exercises.mjs';

const form = document.querySelector('#exercise-form');
const list = document.querySelector('#exercise-list');
const emptyState = document.querySelector('#empty-state');
const entryCount = document.querySelector('#entry-count');
const status = document.querySelector('#status');
let exercises = [];

function showStatus(message) {
  status.textContent = message;
  status.hidden = !message;
}

async function request(path, options = {}) {
  const response = await fetch(path, options);
  let result;
  try {
    result = await response.json();
  } catch {
    throw new Error('El servidor devolvió una respuesta que no se pudo leer.');
  }
  if (!response.ok) throw new Error(result.error || 'La operación no se pudo completar.');
  return result;
}

function setExercises(value) {
  if (!Array.isArray(value) || !value.every(isExercise)) {
    throw new Error('El servidor devolvió una bitácora inválida.');
  }
  exercises = value;
  render();
}

function appendMetadata(container, label, values) {
  const group = document.createElement('section');
  group.className = 'metadata-group';

  const heading = document.createElement('h3');
  heading.textContent = label;

  const items = document.createElement('ul');
  items.className = 'tags';
  for (const value of values) {
    const item = document.createElement('li');
    item.textContent = value;
    items.append(item);
  }

  group.append(heading, items);
  container.append(group);
}

function render() {
  list.replaceChildren();

  for (const exercise of exercises) {
    const item = document.createElement('li');
    item.className = 'exercise-card';

    const heading = document.createElement('h3');
    heading.textContent = exercise.title;

    const link = document.createElement('a');
    link.className = 'exercise-link';
    link.href = exercise.url;
    link.target = '_blank';
    link.rel = 'noopener noreferrer';
    link.textContent = 'Abrir ejercicio ↗';

    const metadata = document.createElement('div');
    metadata.className = 'metadata';
    appendMetadata(metadata, 'Herramientas y tecnologías', exercise.tools);
    appendMetadata(metadata, 'Lenguajes', exercise.languages);
    appendMetadata(metadata, 'Habilidades aprendidas', exercise.skills);

    const remove = document.createElement('button');
    remove.className = 'remove-button';
    remove.type = 'button';
    remove.textContent = 'Eliminar';
    remove.setAttribute('aria-label', `Eliminar ${exercise.title}`);
    remove.addEventListener('click', async () => {
      remove.disabled = true;
      try {
        setExercises(await request(`/api/exercises/${encodeURIComponent(exercise.id)}`, {
          method: 'DELETE',
        }));
        showStatus('Ejercicio eliminado y guardado en el repositorio local.');
      } catch (error) {
        remove.disabled = false;
        showStatus(error.message);
      }
    });

    item.append(heading, link, metadata, remove);
    list.append(item);
  }

  emptyState.hidden = exercises.length > 0;
  entryCount.textContent = `${exercises.length} ${exercises.length === 1 ? 'ejercicio' : 'ejercicios'}`;
}

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  showStatus('');

  const fields = new FormData(form);
  const url = normalizeUrl(String(fields.get('url') ?? ''));
  if (!url) {
    showStatus('Escribe un enlace válido que use http o https.');
    form.elements.namedItem('url').focus();
    return;
  }

  const exercise = {
    id: crypto.randomUUID(),
    title: String(fields.get('title') ?? '').trim(),
    url,
    tools: splitItems(String(fields.get('tools') ?? '')),
    languages: splitItems(String(fields.get('languages') ?? '')),
    skills: splitItems(String(fields.get('skills') ?? '')),
  };
  if (!isExercise(exercise)) {
    showStatus('Completa el nombre, las herramientas, los lenguajes y las habilidades.');
    return;
  }

  const submit = form.querySelector('button[type="submit"]');
  submit.disabled = true;
  try {
    setExercises(await request('/api/exercises', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(exercise),
    }));
    form.reset();
    showStatus('Ejercicio guardado en los archivos del repositorio. Haz git push para compartirlo.');
  } catch (error) {
    showStatus(`No se guardó el ejercicio. ${error.message}`);
  } finally {
    submit.disabled = false;
  }
});

request('/api/exercises')
  .then(setExercises)
  .catch((error) => {
    showStatus(`No se pudo cargar la bitácora. Inicia el servidor con ruby portfolio/server.rb. ${error.message}`);
  });
