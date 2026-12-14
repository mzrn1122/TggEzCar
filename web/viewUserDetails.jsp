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
    Logger logger = Logger.getLogger("viewUserDetails.jsp");
    logger.log(Level.INFO, "Starting viewUserDetails.jsp processing");
    
    String clientid = request.getParameter("userID");
    logger.log(Level.INFO, "Received userID parameter: {0}", clientid);

    // Get user and client data
    AdminOperation dbo = new AdminOperation();
    Client client = null;

    String clientID = "";
    String userid = "";
    String clientName = "";
    String clientAddress = "";
    String clientEmail = "";
    String clientPhone = "";
    String clientImagePath = "";

    // Retrieve user data 
    logger.log(Level.INFO, "Attempting to retrieve client data for userID: {0}", clientid);
    try {
        client = dbo.getClientDataByClientID(clientid);
        logger.log(Level.INFO, "Client data retrieved successfully");
    } catch (Exception e) {
        logger.log(Level.SEVERE, "Error retrieving client data: {0}", e.getMessage());
    }
    
    // Check if the user exists
    if (client == null) {
        logger.log(Level.WARNING, "User not found for client ID: {0}. Redirecting to user management page.", clientid);
        // User not found
        response.sendRedirect("user-management.jsp");
        return;
    } else {
        // Assign to variables
        clientID = client.getClientID();
        logger.log(Level.INFO, "Client ID: {0}", clientID);
        
        userid = client.getUserID();
        logger.log(Level.INFO, "User ID: {0}", userid);
        
        clientName = client.getName();
        logger.log(Level.INFO, "Client Name: {0}", clientName);
        
        clientEmail = client.getEmail();
        logger.log(Level.INFO, "Client Email: {0}", clientEmail);
        
        clientPhone = client.getPhoneNumber();
        logger.log(Level.INFO, "Client Phone: {0}", clientPhone);
        
        clientAddress = client.getAddress();
        logger.log(Level.INFO, "Client Address: {0}", clientAddress);
        
        clientImagePath = client.getProfileImagePath() != null && !client.getProfileImagePath().isEmpty()
                ? client.getProfileImagePath()
                : "images/profile/default_profile.jpg";
        logger.log(Level.INFO, "Client Image Path: {0}", clientImagePath);
        
        logger.log(Level.INFO, "Completed viewUserDetails.jsp processing");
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
        <title>TggEzCar Rental - User Details</title>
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
            @media (max-width: 768px) {
                .profile-picture {
                    width: 120px;
                    height: 120px;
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
                                <h2>User Details</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="user-management.jsp">User Management</a></li>
                                        <li class="breadcrumb-item active">View User</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Messages -->
                        <% if (messageText != null && !messageText.isEmpty()) {%>
                        <div class="alert <%= messageClass%> alert-dismissible fade show" role="alert">
                            <%= messageText%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <% }%>

                        <!-- User Details Card -->
                        <div class="card">
                            <div class="card-body">
                                <%-- Message --%>
                                <div id="div_message" class="text-center mb-4" style="color: blue;"></div>
                                
                                <%-- Profile Picture Section --%>
                                <div class="profile-picture-container">
                                    <img src="<%= request.getContextPath()%>/<%= clientImagePath%>" alt="Profile Picture of <%= clientName%>" class="profile-picture">
                                </div>

                                <%-- User Details Section --%>
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-bordered">
                                            <tr>
                                                <th class="bg-light">Client ID</th>
                                                <td><%= clientID %></td>
                                            </tr>
                                            <tr>
                                                <th class="bg-light">User ID</th>
                                                <td><%= userid %></td>
                                            </tr>
                                            <tr>
                                                <th class="bg-light">Name</th>
                                                <td><%= clientName %></td>
                                            </tr>
                                        </table>
                                    </div>
                                    <div class="col-md-6">
                                        <table class="table table-bordered">
                                            <tr>
                                                <th class="bg-light">Email</th>
                                                <td><%= clientEmail %></td>
                                            </tr>
                                            <tr>
                                                <th class="bg-light">Phone</th>
                                                <td><%= clientPhone %></td>
                                            </tr>
                                            <tr>
                                                <th class="bg-light">Address</th>
                                                <td><%= clientAddress %></td>
                                            </tr>
                                        </table>
                                    </div>
                                </div>

                                <%-- Action Buttons --%>
                                <div class="row mt-4">
                                    <div class="col-12">
                                        <div class="d-flex gap-2">
                                            <a href="user-management.jsp" class="btn btn-secondary">
                                                <i class="fas fa-arrow-left"></i> Back
                                            </a>
                                            <a href="editUserForm.jsp?userID=<%= clientID %>" class="btn btn-warning">
                                                <i class="fas fa-edit"></i> Edit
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