<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" buffer="16kb" autoFlush="true" %>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.User" %>
<%
    Client loggedInClient = (Client) session.getAttribute("client");
    User loggedInUser = (User) session.getAttribute("user");

    if (loggedInClient == null || loggedInUser == null || session.isNew()) {
        request.setAttribute("errorMessage", "You have been logged out due to inactivity.");
        try {
            request.getRequestDispatcher("/index.jsp").forward(request, response);
        } catch (IllegalStateException e) {
            java.util.logging.Logger.getLogger("client-header.jsp").severe("Forward failed: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
        return;
    }

    String clientName = loggedInClient.getName();
    String profileImagePath = loggedInClient.getProfileImagePath() != null && !loggedInClient.getProfileImagePath().isEmpty()
            ? loggedInClient.getProfileImagePath()
            : "images/profile/default_profile.jpg";
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>TggEzCar Rental</title>
        <meta content="width=device-width, initial-scale=1.0" name="viewport">
        <meta content="car rental, vehicle rental, TggEzCar" name="keywords">
        <meta content="TggEzCar Rental - Your trusted car rental service in Kuala Terengganu" name="description">

        <!-- Google Fonts -->
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Barlow:wght@600;700&family=Ubuntu:wght@400;500&display=swap" rel="stylesheet">

        <!-- Icon Fonts -->
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.10.0/css/all.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.4.1/font/bootstrap-icons.css" rel="stylesheet">

        <!-- Bootstrap + Custom CSS -->
        <link href="bootstrap.min.css" rel="stylesheet">
        <link href="style.css" rel="stylesheet">
    </head>

    <body>
        <!-- Topbar Start -->
        <div class="container-fluid bg-light p-0">
            <div class="row gx-0 d-none d-lg-flex">
                <div class="col-lg-7 px-5 text-start">
                    <div class="h-100 d-inline-flex align-items-center py-3 me-4">
                        <small class="fa fa-map-marker-alt text-primary me-2"></small>
                        <small>Kuala Nerus, Terengganu</small>
                    </div>
                    <div class="h-100 d-inline-flex align-items-center py-3">
                        <small class="far fa-clock text-primary me-2"></small>
                        <small>Everyday : 09.00 AM - 09.00 PM</small>
                    </div>
                </div>
                <div class="col-lg-5 px-5 text-end">
                    <div class="h-100 d-inline-flex align-items-center py-3 me-4">
                        <small class="fa fa-phone-alt text-primary me-2"></small>
                        <small>+6012 456 7890</small>
                    </div>
                    <div class="h-100 d-inline-flex align-items-center py-3">
                        <small class="fa fa-envelope text-primary me-2"></small>
                        <small>tggezcar@gmail.com</small>
                    </div>
                </div>
            </div>
        </div>
        <!-- Topbar End -->

        <!-- Navbar Start -->
        <nav class="navbar navbar-expand-lg bg-white navbar-light shadow sticky-top p-0">
            <div class="container">
                <a class="navbar-brand d-flex align-items-center" href="landingpage.jsp">
                    <h2 class="m-0 text-primary"><i class="fa fa-car me-3"></i>TggEzCar Rental</h2>
                </a>
                <button type="button" class="navbar-toggler" data-bs-toggle="collapse" data-bs-target="#navbarCollapse">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navbarCollapse">
                    <div class="navbar-nav ms-auto p-4 p-lg-0">
                        <a href="landingpage.jsp" class="nav-item nav-link"><i class="fas fa-home me-2"></i>Home</a>
                        <a href="available-vehicles.jsp" class="nav-item nav-link"><i class="fas fa-car me-2"></i>Vehicles</a>
                        <a href="mybooking.jsp" class="nav-item nav-link"><i class="fas fa-calendar-alt me-2"></i>My Booking</a>

                        <!-- Profile Dropdown -->
                        <div class="nav-item dropdown">
                            <a href="#" class="nav-link dropdown-toggle d-flex align-items-center" data-bs-toggle="dropdown">
                                <img src="<%= request.getContextPath() + "/" + profileImagePath%>" alt="<%= clientName%>"
                                     class="rounded-circle me-2" style="width: 30px; height: 30px; object-fit: cover;">
                                <span><%= clientName%></span>
                            </a>
                            <div class="dropdown-menu dropdown-menu-end">
                                <a href="profile.jsp" class="dropdown-item"><i class="fas fa-user me-2"></i>Profile</a>
                                <div class="dropdown-divider"></div>
                                <a href="Logout" class="dropdown-item" onclick="return confirm('Are you sure you want to logout?')">
                                    <i class="fas fa-sign-out-alt me-2"></i>Logout
                                </a>
                            </div>
                        </div>
                        <!-- End Profile Dropdown -->
                    </div>
                </div>
            </div>
        </nav>
        <!-- Navbar End -->

        <!-- JS Files -->
        <script src="https://code.jquery.com/jquery-3.6.0.min.js"
        integrity="sha256-/xUj+3OJU5yExlq6GSYGSHk7tPXikynS7ogEvDej/m4=" crossorigin="anonymous"></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"
                integrity="sha384-ka7Sk0Gln4gmtz2MlQnikT1wXgYsOg+OMhuP+IlRH9sENBO0LRn5q+8nbTov4+1p"
        crossorigin="anonymous"></script>
        <script src="js/main.js"></script>

    </body>
</html>
