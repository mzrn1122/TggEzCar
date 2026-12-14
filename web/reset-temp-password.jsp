<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ page import="java.util.logging.Logger" %>
<%@ page import="java.util.logging.Level" %>
<%
    Logger logger = Logger.getLogger("reset-temp-password.jsp");
    logger.log(Level.INFO, "Reset password page accessed");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <title>TggEzCar Rental - Reset Password</title>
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

            .reset-container {
                width: 100%;
                max-width: 800px;
                padding: 2rem;
            }

            .reset-card {
                background-color: #fff;
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
                padding: 2rem;
                transition: var(--transition);
                border: 1px solid rgba(0,0,0,0.05);
            }

            .reset-card:hover {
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

            .login-header {
                margin-bottom: 2rem;
            }

            .login-header h1 {
                color: var(--primary-color);
                font-weight: 700;
            }

            .login-header .lead {
                color: var(--secondary-color);
            }

            .brand-icon {
                color: var(--accent-color);
                margin-right: 0.5rem;
            }
        </style>
    </head>

    <body>
        <div class="reset-container">
            <!-- Logo and Header -->
            <div class="login-header text-center">
                <h1 class="mb-3"><i class="fas fa-car brand-icon"></i>TggEzCar</h1>
                <p class="lead">Reset your temporary password</p>
            </div>
            <div class="reset-card">

                <!-- Message Divs -->
                <div id="message" class="alert alert-success" style="display: ${error == null ? 'none' : 'block'}">${error}</div>
                <div id="error-message" class="alert alert-danger" style="display: ${errorMessage == null ? 'none' : 'block'}">${errorMessage}</div>

                <!-- Reset Password Form -->
                <form id="resetForm" action="ResetTempPass" method="POST" onsubmit="return validateForm()">

                    <div class="mb-3">
                        <label for="newPassword" class="form-label">New Password</label>
                        <input type="password" id="newPassword" name="newPassword" class="form-control" 
                               placeholder="Enter your new password" required>
                    </div>

                    <div class="mb-3">
                        <label for="confirmPassword" class="form-label">Confirm New Password</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" 
                               placeholder="Confirm your new password" required>
                    </div>

                    <div class="d-grid gap-2">
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-key me-2"></i>Reset Password
                        </button>
                    </div>
                </form>

            </div>
        </div>

        <!-- JavaScript Libraries -->
        <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

        <script>
            function validateForm() {
                var newPassword = document.getElementById('newPassword').value;
                var confirmPassword = document.getElementById('confirmPassword').value;

                var errorMessage = document.getElementById('error-message');
                var successMessage = document.getElementById('message');
                
                // Reset messages
                errorMessage.classList.add('d-none');
                successMessage.classList.add('d-none');
                errorMessage.innerHTML = '';
                successMessage.innerHTML = '';

                if (newPassword.length <= 8) {
                    errorMessage.innerHTML = 'New password must be more than 8 characters long.';
                    errorMessage.classList.remove('d-none');
                    return false;
                }

                if (newPassword !== confirmPassword) {
                    errorMessage.innerHTML = 'Passwords do not match.';
                    errorMessage.classList.remove('d-none');
                    return false;
                }

                return true;
            }
        </script>
    </body>
</html>
