<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <title>Login | TggEzCar</title>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">

        <!-- Favicon -->
        <link rel="icon" type="image/x-icon" href="<%= request.getContextPath()%>/images/favicon.ico">

        <!-- Google Fonts -->
        <link href="https://fonts.googleapis.com/css?family=DM+Sans:300,400,700&display=swap" rel="stylesheet">

        <!-- Font Awesome -->
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

        <!-- Bootstrap CSS -->
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">

        <!-- Custom CSS -->
        <style>
            :root {
                --primary-color: #0F172B;
                --secondary-color: #6c757d;
                --accent-color: #FF6B6B;
                --light-color: #f8f9fa;
                --dark-color: #343a40;
                --border-radius: 8px;
                --box-shadow: 0 0 15px rgba(0,0,0,0.05);
                --transition: all 0.3s ease;
            }

            body {
                font-family: 'DM Sans', sans-serif;
                background: linear-gradient(135deg, #f5f7fa 0%, #e4e8eb 100%);
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .login-container {
                width: 100%;
                max-width: 400px;
                padding: 2rem;
            }

            .login-card {
                background-color: #fff;
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
                padding: 2rem;
                transition: var(--transition);
                border: 1px solid rgba(0,0,0,0.05);
            }

            .login-card:hover {
                box-shadow: 0 0 20px rgba(0,0,0,0.1);
            }

            .login-header {
                text-align: center;
                margin-bottom: 2rem;
            }

            .login-header h1 {
                color: var(--primary-color);
                font-size: 2rem;
                font-weight: 700;
                margin-bottom: 0.5rem;
            }

            .login-header p {
                color: var(--secondary-color);
                font-size: 0.9rem;
            }

            .form-label {
                font-weight: 500;
                color: var(--dark-color);
                margin-bottom: 0.5rem;
            }

            .form-control {
                border-radius: var(--border-radius);
                padding: 0.75rem 1rem;
                border: 1px solid #dee2e6;
                transition: var(--transition);
                background-color: var(--light-color);
            }

            .form-control:focus {
                border-color: var(--primary-color);
                box-shadow: 0 0 0 0.2rem rgba(15, 23, 43, 0.15);
                background-color: #fff;
            }

            .form-check-input:checked {
                background-color: var(--primary-color);
                border-color: var(--primary-color);
            }

            .btn-primary {
                background-color: var(--primary-color);
                border-color: var(--primary-color);
                padding: 0.75rem 1.5rem;
                font-weight: 500;
                border-radius: var(--border-radius);
                transition: var(--transition);
            }

            .btn-primary:hover {
                background-color: #1a2a4a;
                border-color: #1a2a4a;
                transform: translateY(-1px);
            }

            .forgot-password {
                color: var(--primary-color);
                text-decoration: none;
                font-size: 0.9rem;
                transition: var(--transition);
            }

            .forgot-password:hover {
                color: var(--accent-color);
                text-decoration: underline;
            }

            .signup-link {
                text-align: center;
                margin-top: 1.5rem;
                color: var(--secondary-color);
                font-size: 0.9rem;
            }

            .signup-link a {
                color: var(--primary-color);
                text-decoration: none;
                font-weight: 500;
                transition: var(--transition);
            }

            .signup-link a:hover {
                color: var(--accent-color);
                text-decoration: underline;
            }

            .error-message {
                color: #dc3545;
                font-size: 0.9rem;
                text-align: center;
                margin-bottom: 1rem;
                padding: 0.75rem;
                border-radius: var(--border-radius);
                background-color: rgba(220, 53, 69, 0.1);
                border: 1px solid rgba(220, 53, 69, 0.2);
            }

            .form-check {
                margin-bottom: 0;
            }

            .form-check-label {
                color: var(--secondary-color);
                font-size: 0.9rem;
            }

            .brand-icon {
                color: var(--accent-color);
                margin-right: 0.5rem;
            }

            .invalid-feedback {
                font-size: 0.875rem;
                color: #dc3545;
            }

            .form-control.is-invalid {
                border-color: #dc3545;
                background-image: none;
            }

            .form-control.is-invalid:focus {
                border-color: #dc3545;
                box-shadow: 0 0 0 0.2rem rgba(220, 53, 69, 0.25);
            }
        </style>
    </head>     
    <body>
        <div class="login-container">
            <div class="login-card">
                
                <!-- Logo and Header -->
                <div class="login-header">
                    <h1><i class="fas fa-car brand-icon" style="color: black;"></i>TggEzCar</h1>
                    <p>Welcome back! Please log in to continue.</p>
                </div>

                <!-- Error Message -->
                <div id="div_message" class="error-message" style="display: ${errorMessage == null ? 'none' : 'block'}">${errorMessage}</div>

                <!-- Login Form -->
                <form id="loginForm" action="Login" method="POST" class="needs-validation" novalidate onsubmit="return validateForm()">
                    <div class="mb-3">
                        <label for="username" class="form-label">
                            <i class="fas fa-user me-1"></i>Username
                        </label>
                        <input type="text" 
                               class="form-control" 
                               id="username" 
                               name="username" 
                               placeholder="Enter your username" 
                               required>
                        <div class="invalid-feedback">
                            Please enter your username
                        </div>
                    </div>

                    <div class="mb-3">
                        <label for="password" class="form-label">
                            <i class="fas fa-lock me-1"></i>Password
                        </label>
                        <input type="password" 
                               class="form-control" 
                               id="password" 
                               name="password" 
                               placeholder="Enter your password" 
                               required>
                        <div class="invalid-feedback">
                            Please enter your password
                        </div>
                    </div>

                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div class="form-check">
                            <input type="checkbox" 
                                   class="form-check-input" 
                                   id="rememberMe" 
                                   checked>
                            <label class="form-check-label" for="rememberMe">
                                Remember Me
                            </label>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fas fa-sign-in-alt me-2"></i>Log In
                    </button>
                </form>

                <!-- Sign Up Link -->
                <div class="signup-link">
                    Don't have an account? 
                    <a href="signup.jsp">Sign up</a>
                </div>
            </div>
        </div>

        <!-- Bootstrap Bundle with Popper -->
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

        <!-- Custom JavaScript -->
        <script>
                    function validateForm() {
                        const username = document.getElementById('username').value;
                        const password = document.getElementById('password').value;
                        const errorMessage = document.getElementById('div_message');

                        // Reset error message
                        errorMessage.style.display = 'none';
                        errorMessage.innerHTML = '';

                        // Validate username
                        if (username.trim() === '') {
                            showError('Username is required.');
                            return false;
                        }

                        // Validate password
                        if (password.trim() === '') {
                            showError('Password is required.');
                            return false;
                        }

                        return true;
                    }

                    function showError(message) {
                        const errorMessage = document.getElementById('div_message');
                        errorMessage.innerHTML = message;
                        errorMessage.style.display = 'block';
                        // Scroll to error message
                        errorMessage.scrollIntoView({ behavior: 'smooth', block: 'center' });
                    }

                    // Form validation
                    (function () {
                        'use strict'
                        var forms = document.querySelectorAll('.needs-validation')
                        Array.prototype.slice.call(forms).forEach(function (form) {
                            form.addEventListener('submit', function (event) {
                                if (!form.checkValidity()) {
                                    event.preventDefault()
                                    event.stopPropagation()
                                }
                                form.classList.add('was-validated')
                            }, false)
                        })
                    })()
        </script>
    </body>
</html>