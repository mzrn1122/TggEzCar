<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.db.DBOperation"%>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.User" %>
<%@ page import="com.vehiclerental.db.Admin" %>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>

<%-- Get user data by ID --%>
<%
    // Initialize logger
    Logger logger = Logger.getLogger("editAdminForm.jsp");
    logger.log(Level.INFO, "Starting editAdminForm.jsp processing");

    String userID = request.getParameter("userID");
    logger.log(Level.INFO, "Received userID parameter: " + userID);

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
    logger.log(Level.INFO, "Attempting to retrieve admin data for userID: " + userID);
    admin = dbo.getAdminDataByAdminID(userID);

    if (admin != null) {
        adminID = admin.getAdminID();
        userid = admin.getUserID();
        adminName = admin.getName();
        adminEmail = admin.getEmail();
        adminPhone = admin.getPhoneNumber();
        profilePicturePath = admin.getProfileImagePath() != null && !admin.getProfileImagePath().isEmpty()
                ? admin.getProfileImagePath()
                : "/images/profile/default_profile.jpg";

        // Log successful admin data retrieval
        logger.log(Level.INFO, "Admin data retrieved successfully - adminID: " + adminID + 
                             ", name: " + adminName + 
                             ", email: " + adminEmail + 
                             ", profileImage: " + profilePicturePath);
    } else {
        // Log failed admin data retrieval and redirect
        logger.log(Level.WARNING, "Failed to retrieve admin data for userID: " + userID + 
                                ". Redirecting to login page.");

        // Redirect to login if admin is not logged in
        response.sendRedirect(request.getContextPath() + "/index.jsp?error=logout");
        return;
    }

    // Handle messages
    String message = request.getParameter("message");
    logger.log(Level.INFO, "Received message parameter: " + message);
    
    String messageText = "";
    String messageClass = "";
    if (message != null) {
        if (message.equals("changesuccess")) {
            messageText = "Profile updated successfully.";
            messageClass = "text-success";
            logger.log(Level.INFO, "Profile update success message displayed for adminID: " + adminID);
        } else if (message.equals("error")) {
            messageText = "Failed to update profile. Please try again.";
            messageClass = "text-danger";
            logger.log(Level.WARNING, "Profile update error message displayed for adminID: " + adminID);
        }
    }
    
    logger.log(Level.INFO, "Completed editAdminForm.jsp processing");
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Edit Admin</title>
        <style>
            .profile-picture {
                width: 150px;
                height: 150px;
                object-fit: cover;
                border-radius: 50%;
                border: 3px solid #fff;
                box-shadow: 0 0 15px rgba(0,0,0,0.1);
                margin-bottom: 1rem;
                cursor: pointer;
                transition: all 0.3s ease;
            }
            .profile-picture:hover {
                border-color: #0F172B;
                transform: scale(1.05);
                box-shadow: 0 0 20px rgba(15, 23, 43, 0.2);
            }
            .profile-picture-container {
                position: relative;
                display: inline-block;
                margin-bottom: 1rem;
            }
            .profile-picture-overlay {
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: rgba(15, 23, 43, 0.7);
                border-radius: 50%;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                opacity: 0;
                transition: all 0.3s ease;
            }
            .profile-picture-container:hover .profile-picture-overlay {
                opacity: 1;
            }
            .profile-picture-overlay i {
                color: white;
                font-size: 1.5rem;
                margin-bottom: 0.5rem;
            }
            .profile-picture-overlay span {
                color: white;
                font-size: 0.8rem;
                text-align: center;
            }
            .profile-picture-actions {
                display: flex;
                gap: 0.5rem;
                justify-content: center;
                margin-top: 1rem;
            }
            .profile-picture-actions button {
                padding: 0.5rem 1rem;
                border-radius: 20px;
                font-size: 0.9rem;
                transition: all 0.3s ease;
            }
            .profile-picture-actions button:hover {
                transform: translateY(-2px);
            }
            .profile-picture-actions .btn-outline-secondary {
                border-color: #6c757d;
                color: #6c757d;
            }
            .profile-picture-actions .btn-outline-secondary:hover {
                background-color: #6c757d;
                color: white;
            }
            .profile-picture-actions .btn-outline-danger {
                border-color: #dc3545;
                color: #dc3545;
            }
            .profile-picture-actions .btn-outline-danger:hover {
                background-color: #dc3545;
                color: white;
            }
            @media (max-width: 768px) {
                .profile-picture {
                    width: 120px;
                    height: 120px;
                }
                .profile-picture-overlay i {
                    font-size: 1.2rem;
                }
                .profile-picture-overlay span {
                    font-size: 0.7rem;
                }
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
                                <h2>Edit Admin</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="user-management.jsp">User Management</a></li>
                                        <li class="breadcrumb-item"><a href="viewAdminDetails.jsp?userID=<%= adminID %>">View Admin</a></li>
                                        <li class="breadcrumb-item active">Edit Admin</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Messages -->
                        <% if (!messageText.isEmpty()) {%>
                        <div class="alert <%= messageClass%> alert-dismissible fade show" role="alert">
                            <%= messageText%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <% }%>

                        <!-- Edit Admin Form Card -->
                        <div class="card shadow mb-4">
                            <div class="card-body">
                                <form action="<%= request.getContextPath()%>/UpdateAdmin" method="post" enctype="multipart/form-data">
                                    <!-- Profile Picture Section -->
                                    <div class="text-center mb-4">
                                        <img src="<%= request.getContextPath()%>/<%= profilePicturePath %>" 
                                             alt="Profile Picture of <%= adminName %>" 
                                             class="rounded-circle profile-picture mb-3" 
                                             id="profilePreview" 
                                             style="width: 150px; height: 150px; object-fit: cover; cursor: pointer;"
                                             onclick="document.getElementById('profilePicture').click()">
                                        
                                        <input type="file" class="form-control-file" id="profilePicture" 
                                               name="profilePicture" accept="image/*" 
                                               onchange="previewImage(this)" style="display: none;">
                                        <div class="mt-2">
                                            <button type="button" class="btn btn-outline-primary btn-sm me-2" 
                                                    onclick="document.getElementById('profilePicture').click()">
                                                <i class="fas fa-camera me-2"></i>Change Picture
                                            </button>
                                            <button type="button" class="btn btn-outline-secondary btn-sm" 
                                                    onclick="resetProfilePicture()">
                                                <i class="fas fa-undo me-2"></i>Reset
                                            </button>
                                        </div>
                                        <small class="text-muted">Recommended size: 300x300 pixels. Max file size: 5MB</small>
                                    </div>

                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label for="adminID" class="form-label">Admin ID</label>
                                            <input type="text" class="form-control" id="adminID" value="<%= adminID %>" disabled>
                                            <input type="hidden" name="adminID" value="<%= adminID %>">
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label for="userID" class="form-label">User ID</label>
                                            <input type="text" class="form-control" id="userID" value="<%= userid %>" disabled>
                                            <input type="hidden" name="userID" value="<%= userid %>">
                                        </div>
                                    </div>

                                    <div class="mb-3">
                                        <label for="name" class="form-label">Name</label>
                                        <input type="text" class="form-control" id="name" name="name" 
                                               value="<%= adminName %>" required>
                                    </div>

                                    <div class="mb-3">
                                        <label for="email" class="form-label">Email</label>
                                        <input type="email" class="form-control" id="email" name="email" 
                                               value="<%= adminEmail %>" disabled>
                                        <input type="hidden" name="email" value="<%= adminEmail %>">
                                    </div>

                                    <div class="mb-3">
                                        <label for="phone" class="form-label">Phone Number</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fas fa-phone"></i></span>
                                            <input type="tel" class="form-control" id="phone" name="phone" 
                                                   value="<%= adminPhone != null ? adminPhone : "" %>" 
                                                   placeholder="Enter phone number">
                                        </div>
                                    </div>

                                    <!-- Action Buttons -->
                                    <div class="d-flex gap-2 mt-4">
                                        <button type="submit" class="btn btn-primary">
                                            <i class="fas fa-save me-2"></i>Save Changes
                                        </button>
                                        <a href="viewAdminDetails.jsp?userID=<%= adminID %>" class="btn btn-secondary">
                                            <i class="fas fa-times me-2"></i>Cancel
                                        </a>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Profile Picture JavaScript -->
        <script>
            function previewImage(input) {
                if (input.files && input.files[0]) {
                    const reader = new FileReader();
                    reader.onload = function (e) {
                        document.getElementById('profilePreview').src = e.target.result;
                    }
                    reader.readAsDataURL(input.files[0]);
                }
            }

            function resetProfilePicture() {
                const defaultImage = '<%= request.getContextPath()%>/<%= profilePicturePath%>';
                document.getElementById('profilePreview').src = defaultImage;
                document.getElementById('profilePicture').value = '';
            }

            function removeProfilePicture() {
                if (confirm('Are you sure you want to remove the profile picture?')) {
                    const defaultImage = '<%= request.getContextPath()%>/images/profile/default_profile.jpg';
                    document.getElementById('profilePreview').src = defaultImage;
                    document.getElementById('profilePicture').value = '';
                }
            }
        </script>
    </body>
</html>