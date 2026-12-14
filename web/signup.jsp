<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <title>TggEzCar Rental - Sign Up</title>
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
                flex-direction: column;
                align-items: center;
                justify-content: center;
            }

            .logo-container {
                text-align: center;
                margin-bottom: 2rem;
            }

            .logo-container img {
                max-width: 200px;
                height: auto;
            }

            .signup-container {
                width: 100%;
                max-width: 800px;
                padding: 2rem;
            }

            .signup-card {
                background-color: #fff;
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
                padding: 2rem;
                transition: var(--transition);
                border: 1px solid rgba(0,0,0,0.05);
            }

            .signup-card:hover {
                box-shadow: 0 0 20px rgba(0,0,0,0.1);
            }

            .form-control {
                border-radius: var(--border-radius);
                border: 1px solid #e0e0e0;
                padding: 0.75rem 1rem;
                transition: var(--transition);
            }

            .form-control:focus {
                border-color: var(--primary-color);
                box-shadow: 0 0 0 0.2rem rgba(15, 23, 43, 0.1);
            }

            .btn-primary {
                background-color: var(--primary-color);
                border: none;
                padding: 0.75rem 1.5rem;
                border-radius: var(--border-radius);
                transition: var(--transition);
            }

            .btn-primary:hover {
                background-color: #1a2942;
                transform: translateY(-1px);
            }

            .alert {
                border-radius: var(--border-radius);
                margin-bottom: 1rem;
            }
        </style>
    </head>

    <body>
        <div class="signup-container">
            <div class="signup-card">

                <!-- Logo and Header -->
                <div class="login-header text-center">
                    <h1 class="mb-3"><i class="fas fa-car brand-icon"></i>TggEzCar</h1>
                    <p class="lead">Create your account to start renting vehicles!</p>
                </div>

                <!-- Message Divs -->
                <div id="error" class="alert alert-success" style="display: ${error == null ? 'none' : 'block'}">${error}</div>
                <div id="error-message" class="alert alert-danger" style="display: ${errorMessage == null ? 'none' : 'block'}">${errorMessage}</div>

                <!-- Register Form -->
                <form id="registerForm" action="Register" method="POST" onsubmit="return validateForm()">
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="username" class="form-label">Username</label>
                            <input type="text" id="username" name="username" class="form-control" 
                                   placeholder="Enter your username" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="email" class="form-label">Email</label>
                            <input type="email" id="email" name="email" class="form-control" 
                                   placeholder="Enter your email" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="password" class="form-label">Password</label>
                            <input type="password" id="password" name="password" class="form-control" 
                                   placeholder="Enter your password" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="repeat-password" class="form-label">Repeat Password</label>
                            <input type="password" id="repeat-password" name="repeat-password" 
                                   class="form-control" placeholder="Repeat your password" required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label for="full-name" class="form-label">Full Name</label>
                        <input type="text" id="full-name" name="full-name" class="form-control" 
                               placeholder="Enter your full name" required>
                    </div>

                    <div class="mb-3">
                        <label for="address" class="form-label">Address</label>
                        <textarea id="address" name="address" class="form-control" 
                                  placeholder="Enter your address" required rows="3"></textarea>
                    </div>

                    <div class="mb-3">
                        <label for="phone-number" class="form-label">Phone Number</label>
                        <input type="text" id="phone-number" name="phone-number" class="form-control" 
                               placeholder="Enter your phone number" required>
                    </div>

                    <div class="d-grid gap-2">
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-user-plus me-2"></i>Sign Up
                        </button>
                    </div>
                </form>

                <div class="text-center mt-4">
                    <div class="small">
                        Already have an account? 
                        <a href="index.jsp" style="text-decoration: none; color: black;" onmouseover="this.style.color='#0d6efd'" onmouseout="this.style.color='black'">Log in here!</a>
                    </div>
                </div>
            </div>
        </div>

        <!-- JavaScript Libraries -->
        <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

        <script>
                    function validateForm() {
                        var username = document.getElementById('username').value;
                        var password = document.getElementById('password').value;
                        var repeatPassword = document.getElementById('repeat-password').value;
                        var email = document.getElementById('email').value;
                        var fullName = document.getElementById('full-name').value;
                        var address = document.getElementById('address').value;
                        var phoneNumber = document.getElementById('phone-number').value;

                        var errorMessage = document.getElementById('error-message');
                        var successMessage = document.getElementById('message');

                        // Reset messages
                        errorMessage.classList.add('d-none');
                        successMessage.classList.add('d-none');
                        errorMessage.innerHTML = '';
                        successMessage.innerHTML = '';

                        if (username.length < 3) {
                            errorMessage.innerHTML = 'Username must be at least 3 characters long.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        if (password.length < 8) {
                            errorMessage.innerHTML = 'Password must be at least 8 characters long.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        if (password !== repeatPassword) {
                            errorMessage.innerHTML = 'Passwords do not match.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        var emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                        if (!emailRegex.test(email)) {
                            errorMessage.innerHTML = 'Please enter a valid email address.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        if (fullName.trim() === '') {
                            errorMessage.innerHTML = 'Full name is required.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        if (address.trim() === '') {
                            errorMessage.innerHTML = 'Address is required.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        var phoneRegex = /^\d{10}$/;
                        if (!phoneRegex.test(phoneNumber)) {
                            errorMessage.innerHTML = 'Please enter a valid 10-digit phone number.';
                            errorMessage.classList.remove('d-none');
                            return false;
                        }

                        return true;
                    }
        </script>
    </body>
</html>