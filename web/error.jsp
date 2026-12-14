<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Oops! Something Went Wrong - TggEzCar Rental</title>

        <link href="img/favicon.ico" rel="icon">

        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Barlow:wght@600;700&family=Ubuntu:wght@400;500&display=swap" rel="stylesheet">

        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.10.0/css/all.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.4.1/font/bootstrap-icons.css" rel="stylesheet">

        <link href="css/bootstrap.min.css" rel="stylesheet">

        <link href="css/style.css" rel="stylesheet">

        <style>
            /* Specific styles for the error page to ensure consistent appearance */
            body {
                background-color: #f8f8f8; /* Use your site's general background */
                color: #333;
                min-height: 100vh; /* Ensure it takes full height */
                display: flex;
                flex-direction: column;
                justify-content: center; /* Center content vertically */
                align-items: center; /* Center content horizontally */
                padding: 20px; /* Add some padding */
            }
            .error-container {
                background-color: #ffffff;
                border-radius: 10px; /* Consistent with your site's rounded elements */
                box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
                padding: 50px;
                max-width: 700px;
                width: 100%;
                text-align: center;
                animation: fadeIn 0.8s ease-out; /* Add a subtle fade-in animation */
            }
            @keyframes fadeIn {
                from {
                    opacity: 0;
                    transform: translateY(-20px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }
            .error-code {
                font-size: 8em;
                font-weight: 700;
                color: #dc3545; /* Bootstrap danger color */
                margin-bottom: 10px;
                text-shadow: 2px 2px 4px rgba(0,0,0,0.1);
            }
            .error-message {
                font-size: 2.5em;
                color: #495057;
                margin-bottom: 20px;
            }
            .error-description {
                font-size: 1.1em;
                line-height: 1.7;
                margin-bottom: 30px;
                color: #6c757d;
            }
            .btn-home {
                background-color: #007bff; /* Bootstrap primary color */
                color: white;
                padding: 12px 25px;
                border-radius: 5px;
                text-decoration: none;
                font-size: 1.1em;
                transition: background-color 0.3s ease;
            }
            .btn-home:hover {
                background-color: #0056b3;
                text-decoration: none;
            }

            /* Styles for developer details (hidden in production) */
            .developer-details {
                margin-top: 40px;
                border-top: 1px solid #eee;
                padding-top: 30px;
                text-align: left;
                color: #495057;
            }
            .developer-details h3 {
                color: #dc3545;
                margin-bottom: 15px;
            }
            .developer-details p {
                margin-bottom: 8px;
                font-size: 0.95em;
            }
            .developer-details pre {
                background-color: #f4f4f4;
                border: 1px solid #ddd;
                padding: 15px;
                border-radius: 5px;
                overflow-x: auto;
                white-space: pre-wrap; /* Allows long lines to wrap */
                word-wrap: break-word; /* Breaks long words */
            }
        </style>
    </head>
    <body>
        <div class="error-container">
            <h1 class="error-code">
                <%
                    Integer statusCode = (Integer) request.getAttribute("javax.servlet.error.status_code");
                    if (statusCode != null) {
                        out.print(statusCode);
                    } else {
                        out.print("500"); // Default to 500 if status code is not available
                    }
                %>
            </h1>
            <h2 class="error-message">Oops! Something Went Wrong.</h2>
            <p class="error-description">
                We're sorry, but an unexpected error occurred on our server. Our team has been notified and is working to fix the problem.
                Please try again in a few moments.
            </p>
            <a href="<%= request.getContextPath()%>/index.jsp" class="btn btn-home">Go to Homepage</a>

            <%
                // IMPORTANT: Only display this in DEVELOPMENT or DEBUG environments!
                // In web.xml, configure a context-param named 'environment' with value 'development' or 'production'.
                // <context-param><param-name>environment</param-name><param-value>development</param-value></context-param>
                boolean isDevelopment = false;
                String env = application.getInitParameter("environment");
                if (env != null && env.equalsIgnoreCase("development")) {
                    isDevelopment = true;
                }

                if (isDevelopment) {
            %>
            <div class="developer-details">
                <h3>Technical Details (For Developers):</h3>
                <p><strong>Request URI:</strong> <%= request.getAttribute("javax.servlet.error.request_uri")%></p>
                <p><strong>Servlet Name:</strong> <%= request.getAttribute("javax.servlet.error.servlet_name")%></p>
                <p><strong>Status Code:</strong> <%= request.getAttribute("javax.servlet.error.status_code")%></p>
                <%
                    Throwable exception = (Throwable) request.getAttribute("javax.servlet.error.exception");
                    if (exception != null) {
                %>
                <p><strong>Exception Type:</strong> <%= exception.getClass().getName()%></p>
                <p><strong>Message:</strong> <%= exception.getMessage()%></p>
                <pre><% exception.printStackTrace(new java.io.PrintWriter(out)); %></pre>
                <%
                } else {
                %>
                <p>No specific exception details available.</p>
                <%
                    }
                %>
            </div>
            <%
                }
            %>
        </div>

    </body>
</html>