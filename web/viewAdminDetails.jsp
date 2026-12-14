<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.db.DBOperation"%>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.User" %>
<%@ page import="com.vehiclerental.db.Admin" %>

<%-- Get user data by ID --%>
<%
    String userID = request.getParameter("userID");

    // Get user and client data
    AdminOperation dbo = new AdminOperation();
    User user = null;
    Admin admin = null;

    String adminID = "";
    String userid = "";
    String adminName = "";
    String adminEmail = "";
    String adminPhone = "";
    String profilePicturePath = "";

    // Retrieve user data 
    admin = dbo.getAdminDataByAdminID(userID);

    // Check if the user exists
    if (admin == null) {
        response.sendRedirect("user-management.jsp");
        return;
    } else {
        // Assign to variables
        adminID = admin.getAdminID();
        userid = admin.getUserID();
        adminName = admin.getName();
        adminEmail = admin.getEmail();
        adminPhone = admin.getPhoneNumber();
        profilePicturePath = admin.getProfileImagePath() != null && !admin.getProfileImagePath().isEmpty()
                ? admin.getProfileImagePath()
                : "images/profile/default_profile.jpg";
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - View Admin Details</title>
        <style>
            .profile-picture-container {
                text-align: center;
                margin-bottom: 1.5rem;
            }
            .profile-picture {
                width: 150px;
                height: 150px;
                object-fit: cover;
                border-radius: 50%;
                border: 2px solid #ddd;
                margin-bottom: 1rem;
            }
            .user-details dt {
                font-weight: 500;
                margin-bottom: 0.5rem;
            }
            .user-details dd {
                margin-bottom: 1rem;
                color: #555;
            }
        </style>
    </head>
    <body>
        <div class="wrapper">
            <!-- Sidebar -->
            <jsp:include page="sidebar.jsp" />

            <!-- Main Content -->
            <div class="main-content">
                <!-- Include Top Navigation -->
                <jsp:include page="top-nav.jsp" />


                <!-- Main Content Area -->
                <div class="content-wrapper">
                    <div class="container-fluid">
                        <div class="row mb-4">
                            <div class="col-12">
                                <h2>Admin Details</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="user-management.jsp">User Management</a></li>
                                        <li class="breadcrumb-item active">View Admin</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Admin Details Card -->
                        <div class="card shadow mb-4">
                            <div class="card-body">
                                <%-- Message --%>
                                <div id="div_message" class="text-center mb-4" style="color: blue;"></div>

                                <%-- Profile Picture Section --%>
                                <div class="profile-picture-container">
                                    <img src="<%= request.getContextPath()%>/<%= profilePicturePath%>" alt="Profile Picture of <%= adminName%>" class="profile-picture">
                                </div>

                                <%-- Display user details --%>
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-bordered">
                                            <tbody>
                                                <tr>
                                                    <th style="width: 30%">Admin ID</th>
                                                    <td><%= adminID %></td>
                                                </tr>
                                                <tr>
                                                    <th>User ID</th>
                                                    <td><%= userid %></td>
                                                </tr>
                                                <tr>
                                                    <th>Name</th>
                                                    <td><%= adminName %></td>
                                                </tr>
                                                <tr>
                                                    <th>Email</th>
                                                    <td><%= adminEmail %></td>
                                                </tr>
                                                <tr>
                                                    <th>Phone Number</th>
                                                    <td><%= admin.getPhoneNumber() != null ? admin.getPhoneNumber() : "Not provided" %></td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                                <%-- Action Buttons --%>
                                <div class="row mt-4">
                                    <div class="col-12">
                                        <div class="d-flex gap-2">
                                            <a href="editAdminForm.jsp?userID=<%= adminID %>" class="btn btn-primary">
                                                <i class="fas fa-edit me-2"></i>Edit Admin
                                            </a>
                                            <a href="user-management.jsp" class="btn btn-secondary">
                                                <i class="fas fa-arrow-left me-2"></i>Back to User Management
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Footer -->
                <jsp:include page="footer.jsp" />
            </div>
        </div>

        <!-- JavaScript Libraries -->
        <script src="https://code.jquery.com/jquery-3.4.1.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.0.0/dist/js/bootstrap.bundle.min.js"></script>
        <script src="lib/wow/wow.min.js"></script>
        <script src="lib/easing/easing.min.js"></script>
        <script src="lib/waypoints/waypoints.min.js"></script>
        <script src="lib/counterup/counterup.min.js"></script>
        <script src="lib/owlcarousel/owl.carousel.min.js"></script>

        <!-- Dashboard JavaScript -->
        <script src="js/dashboard.js"></script>
    </body>
</html>