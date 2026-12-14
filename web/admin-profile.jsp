<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.db.DBOperation"%>
<%@ page import="com.vehiclerental.db.Admin"%>
<%@ page import="com.vehiclerental.db.User"%>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>

<%-- Get admin data from session --%>
<%
    // Initialize logger
    Logger logger = Logger.getLogger("admin-profile.jsp");

    AdminOperation dbo = new AdminOperation();
    User user = null;
    Admin admin = null;

    String adminID = "";
    String userid = "";
    String adminName = "";
    String adminEmail = "";
    String adminPhone = "";
    String profilePicturePath = "";

    // Reassign object passed in session
    user = (User) session.getAttribute("user");
    admin = (Admin) session.getAttribute("admin");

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
        logger.log(Level.INFO, "Admin data retrieved successfully for adminID: " + adminID);
    } else {
        // Log failed admin data retrieval and redirect
        logger.log(Level.WARNING, "Failed to retrieve admin data from session. Redirecting to login page.");

        // Redirect to login if admin is not logged in
        response.sendRedirect(request.getContextPath() + "/index.jsp?error=logout");
        return;
    }

    // Handle messages
    String message = (String) request.getAttribute("message");
    String messageClass = (String) request.getAttribute("messageClass");
    String messageText = "";

    if (message != null) {
        messageText = message;
        logger.log(Level.INFO, "Message received: " + message);
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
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
                        <h2 class="mb-4">Admin Profile</h2>

                        <% if (messageText != null && !messageText.isEmpty()) {%>
                        <div class="alert <%= messageClass%> alert-dismissible fade show" role="alert">
                            <%= messageText%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <% }%>

                        <div class="card">
                            <div class="card-body">
                                <form action="UpdateAdmin" method="post" enctype="multipart/form-data">
                                    <!-- Profile Picture Section -->
                                    <div class="text-center mb-4">
                                        <img src="<%= request.getContextPath()%>/<%= profilePicturePath%>" 
                                             alt="Profile Picture" 
                                             class="rounded-circle profile-picture mb-3" 
                                             id="profilePreview" 
                                             style="width: 150px; height: 150px; object-fit: cover; cursor: pointer;"
                                             onclick="document.getElementById('profilePicture').click()">
                                        <div class="mb-2">
                                            <input type="file" class="form-control-file" id="profilePicture" 
                                                   name="profilePicture" accept="image/*" 
                                                   onchange="previewImage(this)" style="display: none;">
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
                                            <input type="text" class="form-control" id="adminID" value="<%= adminID%>" disabled>
                                            <input type="hidden" name="adminID" value="<%= adminID%>">
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label for="userID" class="form-label">User ID</label>
                                            <input type="text" class="form-control" id="userID" value="<%= userid%>" disabled>
                                            <input type="hidden" name="userID" value="<%= userid%>">
                                        </div>
                                    </div>

                                    <div class="mb-3">
                                        <label for="name" class="form-label">Name</label>
                                        <input type="text" class="form-control" id="name" name="name" 
                                               value="<%= adminName%>" required>
                                    </div>

                                    <div class="mb-3">
                                        <label for="email" class="form-label">Email</label>
                                        <input type="email" class="form-control" id="email" name="email" 
                                               value="<%= adminEmail%>" required>
                                    </div>

                                    <div class="mb-3">
                                        <label for="phone" class="form-label">Phone Number</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fas fa-phone"></i></span>
                                            <input type="tel" class="form-control" id="phone" name="phone" 
                                                   value="<%= adminPhone != null ? adminPhone : ""%>" 
                                                   placeholder="Enter phone number">
                                        </div>
                                    </div>

                                    <div class="d-flex justify-content-end gap-2">
                                        <a href="user-management.jsp" class="btn btn-outline-secondary">
                                            <i class="fas fa-times me-2"></i>Cancel
                                        </a>
                                        <button type="submit" class="btn btn-primary">
                                            <i class="fas fa-save me-2"></i>Save Changes
                                        </button>
                                    </div>
                                </form>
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
        </script>
    </body>
</html> 