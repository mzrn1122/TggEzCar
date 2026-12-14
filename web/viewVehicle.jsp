<%-- 
    Document   : viewVehicle.jsp
    Created on : 18 May 2025, 1:40:12 am
    Author     : user
--%>

<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String idParam = request.getParameter("id");
    int vehicleID = 0;
    String brand = "", model = "", category = "", registrationNo = "";
    int year = 0, mileage = 0;
    double rate = 0.0;
    boolean availability = true;
    String vehicleImagePath = "";
    String fuelType = "", transmission = "";

    // Check if the 'id' parameter is valid and parse it
    if (idParam != null && !idParam.trim().isEmpty()) {
        try {
            vehicleID = Integer.parseInt(idParam.trim());
        } catch (NumberFormatException e) {
            // Handle invalid number format
            out.println("<h3>Invalid vehicle ID</h3>");
        }
    } else {
        // Handle case when 'id' is missing or empty
        out.println("<h3>Vehicle ID is missing</h3>");
    }

    // Fetch vehicle details
    if (vehicleID > 0) {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM vehicles WHERE vehicleID = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, vehicleID);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                brand = rs.getString("brand");
                model = rs.getString("model");
                year = rs.getInt("manufacturingYear");
                availability = rs.getBoolean("availability");
                category = rs.getString("category");
                fuelType = rs.getString("fuelType");
                transmission = rs.getString("transmissionType");
                mileage = rs.getInt("mileage");
                rate = rs.getDouble("ratePerDay");
                registrationNo = rs.getString("registrationNo");
                vehicleImagePath = rs.getString("vehicleImagePath");
            }
        } catch (SQLException e) {
            // Handle SQL exceptions
            e.printStackTrace();
            out.println("<h3>Error fetching vehicle details</h3>");
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Vehicle Details</title>
        <style>
            .vehicle-gallery {
                position: relative;
                background: #f8f9fa;
                border-radius: 8px;
                padding: 15px;
                margin-bottom: 20px;
            }
            .main-image {
                width: 100%;
                height: 250px;
                object-fit: cover;
                border-radius: 8px;
                box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            }
            .image-placeholder {
                width: 100%;
                height: 250px;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                background: #e9ecef;
                border-radius: 8px;
            }
            .image-placeholder i {
                font-size: 3rem;
                color: #6c757d;
                margin-bottom: 0.5rem;
            }
            .vehicle-info {
                background: white;
                border-radius: 8px;
                padding: 20px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            }
            .info-table {
                margin-bottom: 0;
            }
            .info-table th {
                width: 40%;
                background: #f8f9fa;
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
                                <h2>Vehicle Details</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="vehicleManagement.jsp">Vehicle Management</a></li>
                                        <li class="breadcrumb-item active">View Vehicle</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Vehicle Details Card -->
                        <div class="card">
                            <div class="card-body">
                                <div class="row">
                                    <!-- Vehicle Image Section -->
                                    <div class="col-md-5">
                                        <div class="vehicle-gallery">
                                            <% if (vehicleImagePath != null && !vehicleImagePath.isEmpty()) { %>
                                                <img src="<%= request.getContextPath() %>/<%= vehicleImagePath %>" 
                                                     alt="<%= brand %> <%= model %>" 
                                                     class="main-image">
                                            <% } else { %>
                                                <div class="image-placeholder">
                                                    <i class="fas fa-car"></i>
                                                    <p class="text-muted">No image available</p>
                                                </div>
                                            <% } %>
                                        </div>
                                    </div>
                                    
                                    <!-- Vehicle Information -->
                                    <div class="col-md-7">
                                        <div class="vehicle-info">
                                            <h3 class="mb-4"><%= brand %> <%= model %></h3>
                                            <div class="row">
                                                <div class="col-md-6">
                                                    <table class="table info-table">
                                                        <tr>
                                                            <th>Vehicle ID</th>
                                                            <td><%= vehicleID %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Brand</th>
                                                            <td><%= brand %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Model</th>
                                                            <td><%= model %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Manufacturing Year</th>
                                                            <td><%= year %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Fuel</th>
                                                            <td><%= fuelType %></td>
                                                        </tr>
                                                    </table>
                                                </div>
                                                <div class="col-md-6">
                                                    <table class="table info-table">
                                                        <tr>
                                                            <th>Category</th>
                                                            <td><%= category %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Mileage</th>
                                                            <td><%= mileage %> km</td>
                                                        </tr>
                                                        <tr>
                                                            <th>Rate Per Day</th>
                                                            <td>RM <%= String.format("%.2f", rate) %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Transmission</th>
                                                            <td><%= transmission %></td>
                                                        </tr>
                                                        <tr>
                                                            <th>Registration No</th>
                                                            <td><%= registrationNo %></td>
                                                        </tr>
                                                    </table>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- Action Buttons -->
                                <div class="row mt-4">
                                    <div class="col-12">
                                        <div class="d-flex gap-2">
                                            <a href="vehicleManagement.jsp" class="btn btn-secondary">
                                                <i class="fas fa-arrow-left"></i> Back
                                            </a>
                                            <a href="editVehicle.jsp?id=<%= vehicleID %>" class="btn btn-warning">
                                                <i class="fas fa-edit"></i> Edit
                                            </a>
                                            <a href="vehicleMaintenanceHistory.jsp?vehicleID=<%= vehicleID %>" class="btn btn-info">
                                                <i class="fas fa-history"></i> Maintenance History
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

