<%-- 
    Document   : deleteVehicle
    Created on : 17 May 2025, 6:20:39 pm
    Author     : user
--%>

<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // FIXED: Trim any leading/trailing spaces
    int vehicleID = Integer.parseInt(request.getParameter("id").trim());
    String model = "", brand = "";

    try (Connection conn = DBConnection.getConnection()) {
        String sql = "SELECT model, brand FROM vehicles WHERE vehicleID = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, vehicleID);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            model = rs.getString("model");
            brand = rs.getString("brand");
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Delete Vehicle</title>
    </head>

    <body>
        <div class="wrapper">
            <!-- Sidebar -->
            <jsp:include page="sidebar.jsp" />

            <!-- Main Content -->
            <div class="main-content">
                <!-- Top Navigation -->
                <nav class="navbar navbar-expand-lg bg-white navbar-light shadow sticky-top p-0">
                    <div class="container-fluid">
                        <button type="button" class="btn btn-primary" id="sidebarCollapse">
                            <i class="fas fa-bars"></i>
                        </button>
                        <div class="d-flex align-items-center">
                            <div class="dropdown">
                                <button class="btn btn-link dropdown-toggle" type="button" id="userDropdown" data-bs-toggle="dropdown" aria-expanded="false">
                                    <i class="fas fa-user-circle fa-2x"></i>
                                </button>
                                <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="userDropdown">
                                    <li><a class="dropdown-item" href="#"><i class="fas fa-user me-2"></i>Profile</a></li>
                                    <li><a class="dropdown-item" href="#"><i class="fas fa-cog me-2"></i>Settings</a></li>
                                    <li><hr class="dropdown-divider"></li>
                                    <li><a class="dropdown-item" href="#"><i class="fas fa-sign-out-alt me-2"></i>Logout</a></li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </nav>

                <!-- Main Content Area -->
                <div class="content-wrapper">
                    <div class="container-fluid">
                        <div class="row mb-4">
                            <div class="col-12">
                                <h2>Delete Vehicle</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="vehicles">Vehicle Management</a></li>
                                        <li class="breadcrumb-item active">Delete Vehicle</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Delete Confirmation Card -->
                        <div class="card">
                            <div class="card-body">
                                <div class="alert alert-danger" role="alert">
                                    <h4 class="alert-heading"><i class="fas fa-exclamation-triangle me-2"></i>Confirm Deletion</h4>
                                    <p class="mb-0">Are you sure you want to delete the following vehicle?</p>
                                </div>

                                <div class="vehicle-details p-4 bg-light rounded mb-4">
                                    <h5 class="mb-3">Vehicle Details</h5>
                                    <div class="row">
                                        <div class="col-md-6">
                                            <p><strong>Brand:</strong> <%= brand%></p>
                                        </div>
                                        <div class="col-md-6">
                                            <p><strong>Model:</strong> <%= model%></p>
                                        </div>
                                    </div>
                                </div>

                                <form action="deleteVehicle" method="post">
                                    <input type="hidden" name="vehicleID" value="<%= vehicleID%>">
                                    <div class="d-flex gap-2">
                                        <button type="submit" class="btn btn-danger">
                                            <i class="fas fa-trash-alt me-2"></i>Yes, Delete Vehicle
                                        </button>
                                        <a href="vehicles" class="btn btn-secondary">
                                            <i class="fas fa-times me-2"></i>Cancel
                                        </a>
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
    </body>
</html>
