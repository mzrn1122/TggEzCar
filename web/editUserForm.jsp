<%-- Import required classes --%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.User" %>
<%@ page import="com.vehiclerental.db.Admin" %>
<%@ page import="java.util.logging.Logger" %>
<%@ page import="java.util.logging.Level" %>

<%-- Get user data by ID --%>
<%
    // Initialize logger
    Logger logger = Logger.getLogger("editUserForm");
    logger.setLevel(Level.ALL);
    
    String userID = request.getParameter("userID");
    logger.info("Retrieving user data for ID: " + userID);

    // Get user and client data
    AdminOperation dbo = new AdminOperation();
    User user = null;
    Client client = null;

    String clientID = "";
    String clientName = "";
    String clientAddress = "";
    String clientEmail = "";
    String clientPhone = "";
    String clientImagePath = "";

    try {
        // Retrieve user data 
        client = dbo.getClientDataByClientID(userID);
        logger.info("Client data retrieved successfully");

        // Check if the user exists
        if (client == null) {
            logger.warning("User not found for ID: " + userID);
            // User not found
            response.sendRedirect("user-management.jsp");
            return;
        } else {
            // Assign to variables
            clientID = client.getClientID();
            clientName = client.getName();
            clientEmail = client.getEmail();
            clientPhone = client.getPhoneNumber();
            clientAddress = client.getAddress();
            clientImagePath = client.getProfileImagePath() != null && !client.getProfileImagePath().isEmpty()
                    ? client.getProfileImagePath()
                    : "images/profile/default_profile.jpg";
            
            logger.info("User data loaded successfully - ID: " + clientID + 
                ", Name: " + clientName + 
                ", Email: " + clientEmail + 
                ", Phone: " + clientPhone + 
                ", Address: " + clientAddress + 
                ", Image Path: " + clientImagePath);
        }
    } catch (Exception e) {
        logger.severe("Error retrieving user data: " + e.getMessage());
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Edit User</title>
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
                                <h2>Edit User</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="user-management.jsp">User Management</a></li>
                                        <li class="breadcrumb-item"><a href="viewUserDetails.jsp?userID=<%= clientID %>">View User</a></li>
                                        <li class="breadcrumb-item active">Edit User</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Edit User Form Card -->
                        <div class="card">
                            <div class="card-body">
                                <form action="${pageContext.request.contextPath}/UpdateClient" method="post" enctype="multipart/form-data">
                                    <%-- Message --%>
                                    <div id="div_message" class="text-center mb-4">
                                        <% if (request.getAttribute("error") != null) { %>
                                            <div class="alert alert-danger">
                                                <%= request.getAttribute("error") %>
                                            </div>
                                        <% } %>
                                        <% if (request.getAttribute("success") != null) { %>
                                            <div class="alert alert-success">
                                                <%= request.getAttribute("success") %>
                                            </div>
                                        <% } %>
                                    </div>

                                    <%-- Profile Picture Section --%>
                                    <div class="text-center mb-4">
                                        <img src="<%= request.getContextPath() %>/<%= clientImagePath %>" 
                                             alt="Profile Picture of <%= clientName %>" 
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
                                        <div class="col-md-6">
                                            <div class="form-group mb-3">
                                                <label for="clientID">Client ID</label>
                                                <input type="text" class="form-control" id="clientID" name="clientID" value="<%= clientID %>" disabled>
                                                <input type="hidden" name="clientID" value="<%= clientID %>">
                                            </div>
                                            <div class="form-group mb-3">
                                                <label for="name">Name</label>
                                                <input type="text" class="form-control" id="name" name="name" value="<%= clientName %>" required>
                                            </div>
                                            <div class="form-group mb-3">
                                                <label for="email">Email</label>
                                                <input type="email" class="form-control" id="email" name="email" value="<%= clientEmail %>" required>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="form-group mb-3">
                                                <label for="phone">Phone</label>
                                                <input type="tel" class="form-control" id="phone" name="phone" value="<%= clientPhone != null ? clientPhone : "" %>">
                                            </div>
                                            <div class="form-group mb-3">
                                                <label for="address">Address</label>
                                                <textarea class="form-control" id="address" name="address" rows="3"><%= clientAddress != null ? clientAddress : "" %></textarea>
                                            </div>
                                        </div>
                                    </div>

                                    <%-- Action Buttons --%>
                                    <div class="row mt-4">
                                        <div class="col-12">
                                            <div class="d-flex gap-2">
                                                <button type="submit" class="btn btn-primary">
                                                    <i class="fas fa-save me-2"></i>Save Changes
                                                </button>
                                                <a href="viewUserDetails.jsp?userID=<%= clientID %>" class="btn btn-secondary">
                                                    <i class="fas fa-times me-2"></i>Cancel
                                                </a>
                                            </div>
                                        </div>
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
        
        <!-- Profile Picture Preview Script -->
        <script>
            function previewImage(input) {
                if (input.files && input.files[0]) {
                    var reader = new FileReader();
                    reader.onload = function(e) {
                        document.getElementById('profilePreview').src = e.target.result;
                    }
                    reader.readAsDataURL(input.files[0]);
                }
            }
            
            function resetProfilePicture() {
                document.getElementById('profilePicture').value = '';
                document.getElementById('profilePreview').src = '<%= request.getContextPath() %>/<%= clientImagePath %>';
            }
        </script>
    </body>
</html>