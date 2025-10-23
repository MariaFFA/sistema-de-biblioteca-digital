const API_BASE_URL = 'http://localhost:3000'; 

const loginForm = document.getElementById('login-form');
const signupForm = document.getElementById('signup-form');
const loginErrorEl = document.getElementById('login-error');
const signupErrorEl = document.getElementById('signup-error');

loginForm.addEventListener('submit', async (event) => {
    event.preventDefault(); 
    loginErrorEl.textContent = ''; 

    const email = document.getElementById('login-email').value;
    const password = document.getElementById('login-password').value;

    try {
        const response = await fetch(`${API_BASE_URL}/login`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify({
                user: { email, password }
            })
        });

        const authToken = response.headers.get('Authorization');

        const responseData = await response.json();

        if (!response.ok || !authToken) {
            throw new Error(responseData.error || responseData.status?.message || 'Erro ao fazer login.');
        }

        console.log('Login successful:', responseData);
        localStorage.setItem('authToken', authToken);
        window.location.href = 'app.html';

    } catch (error) {
        console.error('Login error:', error);
        loginErrorEl.textContent = error.message;
    }
});

signupForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    signupErrorEl.textContent = '';

    const email = document.getElementById('signup-email').value;
    const password = document.getElementById('signup-password').value;
    const passwordConfirmation = document.getElementById('signup-password-conf').value;

    if (password !== passwordConfirmation) {
        signupErrorEl.textContent = 'As senhas não conferem.';
        return;
    }

    try {
        const response = await fetch(`${API_BASE_URL}/signup`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify({
                user: { email, password, password_confirmation: passwordConfirmation }
            })
        });

        const responseData = await response.json();

        if (!response.ok) {
            const errorMessages = responseData.status?.errors?.join(', ') || 'Erro ao cadastrar.';
            throw new Error(errorMessages);
        }

        console.log('Signup successful:', responseData);
        alert('Cadastro realizado com sucesso! Faça o login.');
        signupForm.reset();

    } catch (error) {
        console.error('Signup error:', error);
        signupErrorEl.textContent = error.message;
    }
});

if (localStorage.getItem('authToken')) {
    console.log('Token found, redirecting to app...');
    window.location.href = 'app.html';
}