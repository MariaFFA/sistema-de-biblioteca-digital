const API_BASE_URL = 'http://localhost:3000'; 

const logoutButton = document.getElementById('logout-button');
const materialsListDiv = document.getElementById('materials-list');
const searchInput = document.getElementById('search-input');
const searchButton = document.getElementById('search-button');
const paginationControlsDiv = document.getElementById('pagination-controls');
let currentPage = 1; 

let authors = { Person: [], Institution: [] }; 
const addMaterialForm = document.getElementById('add-material-form');
const materialTypeSelect = document.getElementById('material-type');
const authorTypeSelect = document.getElementById('material-author-type');
const authorIdSelect = document.getElementById('material-author-id');
const addMaterialErrorEl = document.getElementById('add-material-error');
const bookFieldsDiv = document.getElementById('book-fields');
const articleFieldsDiv = document.getElementById('article-fields');
const videoFieldsDiv = document.getElementById('video-fields');

const authToken = localStorage.getItem('authToken');
if (!authToken) {
    console.log('No token found, redirecting to login...');
    window.location.href = 'index.html'; 
}

logoutButton.addEventListener('click', () => {
    localStorage.removeItem('authToken'); 
    window.location.href = 'index.html'; 
});

async function fetchAndDisplayMaterials(page = 1, query = '') {
    materialsListDiv.innerHTML = '<p>Carregando...</p>'; 
    paginationControlsDiv.innerHTML = ''; 

    let url = `${API_BASE_URL}/api/v1/materials?page=${page}`;
    if (query) {
        url += `&q=${encodeURIComponent(query)}`; 
    }

    try {
        const response = await fetch(url, {
            method: 'GET',
            headers: {
                'Authorization': authToken, 
                'Accept': 'application/json'
            }
        });

        if (!response.ok) {
            if (response.status === 401) { 
                localStorage.removeItem('authToken');
                window.location.href = 'index.html';
            }
            throw new Error(`Erro ao buscar materiais: ${response.statusText}`);
        }

        const data = await response.json();
        
        materialsListDiv.innerHTML = ''; 

        if (data.materials && data.materials.length > 0) {
            data.materials.forEach(material => {
                const materialDiv = document.createElement('div');
                materialDiv.innerHTML = `
                    <h3>${material.title || 'Sem Título'} (${material.type})</h3>
                    <p><strong>Status:</strong> ${material.status}</p>
                    <p><strong>Descrição:</strong> ${material.description || 'N/A'}</p>
                    <p><strong>Autor ID:</strong> ${material.author_id} (${material.author_type})</p>
                    ${material.isbn ? `<p><strong>ISBN:</strong> ${material.isbn}</p>` : ''}
                    ${material.numero_de_paginas ? `<p><strong>Páginas:</strong> ${material.numero_de_paginas}</p>` : ''}
                    ${material.doi ? `<p><strong>DOI:</strong> ${material.doi}</p>` : ''}
                    ${material.duracao_minutos ? `<p><strong>Duração:</strong> ${material.duracao_minutos} min</p>` : ''}
                    <small>Criado em: ${new Date(material.created_at).toLocaleDateString()}</small>
                `;
                materialsListDiv.appendChild(materialDiv);
            });

            currentPage = data.meta.current_page;
            renderPagination(data.meta);

        } else {
            materialsListDiv.innerHTML = '<p>Nenhum material encontrado.</p>';
        }

    } catch (error) {
        console.error('Fetch materials error:', error);
        materialsListDiv.innerHTML = `<p class="error-message">Erro ao carregar materiais: ${error.message}</p>`;
    }
}

function renderPagination(meta) {
     const prevButton = document.createElement('button');
     prevButton.textContent = 'Anterior';
     prevButton.disabled = !meta.prev_page; 
     prevButton.addEventListener('click', () => {
         if (meta.prev_page) {
             fetchAndDisplayMaterials(meta.prev_page, searchInput.value);
         }
     });

     const nextButton = document.createElement('button');
     nextButton.textContent = 'Próxima';
     nextButton.disabled = !meta.next_page; 
     nextButton.addEventListener('click', () => {
         if (meta.next_page) {
             fetchAndDisplayMaterials(meta.next_page, searchInput.value);
         }
     });

     const pageInfo = document.createElement('span');
     pageInfo.textContent = `Página ${meta.current_page} de ${meta.total_pages} (${meta.total_count} itens)`;

     paginationControlsDiv.appendChild(prevButton);
     paginationControlsDiv.appendChild(pageInfo);
     paginationControlsDiv.appendChild(nextButton);
}

searchButton.addEventListener('click', () => {
    fetchAndDisplayMaterials(1, searchInput.value); 
});

searchInput.addEventListener('keypress', (event) => {
     if (event.key === 'Enter') {
         fetchAndDisplayMaterials(1, searchInput.value);
     }
});

async function fetchAuthors() {
    try {
        const [peopleRes, institutionsRes] = await Promise.all([
            fetch(`${API_BASE_URL}/api/v1/people`, { headers: { 'Authorization': authToken, 'Accept': 'application/json' } }),
            fetch(`${API_BASE_URL}/api/v1/institutions`, { headers: { 'Authorization': authToken, 'Accept': 'application/json' } })
        ]);

        if (!peopleRes.ok || !institutionsRes.ok) {
            throw new Error('Erro ao buscar autores.');
        }

        authors.Person = await peopleRes.json();
        authors.Institution = await institutionsRes.json();
        console.log('Autores carregados:', authors);
        populateAuthorsSelect(); 

    } catch (error) {
        console.error('Fetch authors error:', error);
        addMaterialErrorEl.textContent = 'Não foi possível carregar a lista de autores.';
    }
}

function populateAuthorsSelect() {
    const selectedType = authorTypeSelect.value;
    authorIdSelect.innerHTML = '<option value="">--Selecione--</option>'; 
    authorIdSelect.disabled = true; 

    if (selectedType && authors[selectedType]) {
        authors[selectedType].forEach(author => {
            const option = document.createElement('option');
            option.value = author.id;
            option.textContent = author.nome; 
            authorIdSelect.appendChild(option);
        });
        if(authors[selectedType].length > 0) {
             authorIdSelect.disabled = false; 
        } else {
             authorIdSelect.innerHTML = '<option value="">--Nenhum autor deste tipo cadastrado--</option>';
        }
    } else if (selectedType) {
         authorIdSelect.innerHTML = '<option value="">--Carregando ou falha ao buscar autores--</option>';
    } else {
         authorIdSelect.innerHTML = '<option value="">--Selecione o Tipo Primeiro--</option>';
    }
}

authorTypeSelect.addEventListener('change', populateAuthorsSelect);

function handleMaterialTypeChange() {
    const selectedType = materialTypeSelect.value;
    bookFieldsDiv.style.display = 'none';
    articleFieldsDiv.style.display = 'none';
    videoFieldsDiv.style.display = 'none';
    
    // Reset required status for all specific fields first
    const specificInputs = addMaterialForm.querySelectorAll('.specific-fields input');
    specificInputs.forEach(input => input.required = false);


    if (selectedType === 'Book') {
        bookFieldsDiv.style.display = 'block';
        document.getElementById('material-isbn').required = true;
        document.getElementById('material-pages').required = true;
    } else if (selectedType === 'Article') {
        articleFieldsDiv.style.display = 'block';
        document.getElementById('material-doi').required = true;
    } else if (selectedType === 'Video') {
        videoFieldsDiv.style.display = 'block';
        document.getElementById('material-duration').required = true;
    }
}

materialTypeSelect.addEventListener('change', handleMaterialTypeChange);

addMaterialForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    addMaterialErrorEl.textContent = '';

    const materialData = {
        type: materialTypeSelect.value,
        title: document.getElementById('material-title').value,
        description: document.getElementById('material-description').value,
        status: document.getElementById('material-status').value,
        author_type: authorTypeSelect.value,
        author_id: authorIdSelect.value,
    };

    if (materialData.type === 'Book') {
        materialData.isbn = document.getElementById('material-isbn').value;
        materialData.numero_de_paginas = document.getElementById('material-pages').value;
    } else if (materialData.type === 'Article') {
        materialData.doi = document.getElementById('material-doi').value;
    } else if (materialData.type === 'Video') {
        materialData.duracao_minutos = document.getElementById('material-duration').value;
    }
    
    console.log('Sending material data:', materialData);

    try {
        const response = await fetch(`${API_BASE_URL}/api/v1/materials`, {
            method: 'POST',
            headers: {
                'Authorization': authToken,
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify({ material: materialData }) 
        });

        const responseData = await response.json();

        if (!response.ok) {
             const errorMessages = responseData.errors?.join(', ') || 'Erro ao adicionar material.';
             throw new Error(errorMessages);
        }

        console.log('Material added:', responseData);
        alert('Material adicionado com sucesso!');
        addMaterialForm.reset(); 
        handleMaterialTypeChange(); 
        populateAuthorsSelect(); 
        fetchAndDisplayMaterials(currentPage); 

    } catch (error) {
        console.error('Add material error:', error);
        addMaterialErrorEl.textContent = error.message;
    }
});

async function initialLoad() {
    await fetchAuthors(); 
    fetchAndDisplayMaterials(); 
}
initialLoad();