<%-- 
    Document   : editVehicle
    Created on : 18 May 2025, 1:35:23 am
    Author     : user
--%>

<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Retrieve the vehicle ID from the request
    int vehicleID = Integer.parseInt(request.getParameter("id").trim());
    String brand = "", model = "", category = "", registrationNo = "";
    int year = 0, mileage = 0;
    double rate = 0.0;
    boolean availability = true;
    String vehicleImagePath = "";  // Add image path variable
    String fuelType = "", transmission = "";

    // Debugging: Use logging instead of System.out.println
    log("Vehicle ID: " + vehicleID); // Logs the vehicleID to the server logs

    // Establish database connection
    try (Connection conn = DBConnection.getConnection()) {
        // Prepare SQL query to retrieve the vehicle details
        String sql = "SELECT * FROM vehicles WHERE vehicleID = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, vehicleID);
        ResultSet rs = ps.executeQuery();

        // Debugging: Check if result set is empty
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
            vehicleImagePath = rs.getString("vehicleImagePath");  // Get image path from database

            // Debugging: Use logging to print out retrieved data
            log("Brand: " + brand);
            log("Model: " + model);
            log("Category: " + category);
            log("Registration No: " + registrationNo);
        } else {
            // Debugging: If no results are found
            log("No vehicle found with ID: " + vehicleID);
        }
    } catch (SQLException e) {
        // Log any errors that occur during database interaction
        e.printStackTrace(); // Print the error in the logs
        log("Error fetching vehicle details: " + e.getMessage()); // Log the error message
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Edit Vehicle</title>
        <style>
            .vehicle-image-container {
                text-align: center;
                margin-bottom: 1.5rem;
            }
            .vehicle-image {
                width: 300px;
                height: 200px;
                object-fit: cover;
                border-radius: 8px;
                border: 2px solid #ddd;
                margin-bottom: 1rem;
                cursor: pointer;
                transition: border-color 0.3s ease;
            }
            .vehicle-image:hover {
                border-color: #007bff;
            }
            .vehicle-image-actions {
                display: flex;
                gap: 0.5rem;
                justify-content: center;
            }
            .btn-sm {
                font-size: 0.875rem;
                padding: 0.25rem 0.5rem;
            }
            .message {
                font-size: 1rem;
                margin-bottom: 1rem;
                text-align: center;
            }
        </style>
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
                                <h2>Edit Vehicle</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="vehicleManagement.jsp">Vehicle Management</a></li>
                                        <li class="breadcrumb-item active">Edit Vehicle</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Edit Vehicle Form Card -->
                        <div class="card">
                            <div class="card-body">
                                <form action="ExtendedUpdateVehicle" method="post" enctype="multipart/form-data">
                                    <input type="hidden" name="vehicleID" value="<%= vehicleID%>">
                                    <input type="hidden" name="currentImagePath" value="<%= vehicleImagePath%>">

                                    <!-- Vehicle Image Section -->
                                    <div class="form-group mb-3 vehicle-image-container">
                                        <label for="vehicleImage">Vehicle Image</label><br>
                                             <img src="<%= request.getContextPath()%>/<%= vehicleImagePath != null && !vehicleImagePath.isEmpty()
                                                     ? vehicleImagePath
                                                     : "/images/vehicles/default_vehicle.jpg"%>" 
                                             alt="Vehicle Image" 
                                             class="vehicle-image" 
                                             id="vehiclePreview" 
                                             onclick="document.getElementById('vehicleImage').click()">
                                        <div class="vehicle-image-actions">
                                            <input type="file" 
                                                   class="form-control-file" 
                                                   id="vehicleImage" 
                                                   name="vehicleImage" 
                                                   accept="image/*" 
                                                   onchange="previewImage(this)" 
                                                   style="display: none;">
                                            <button type="button" 
                                                    class="btn btn-outline-primary btn-sm" 
                                                    onclick="document.getElementById('vehicleImage').click()">
                                                Change
                                            </button>
                                            <button type="button" 
                                                    class="btn btn-outline-secondary btn-sm" 
                                                    onclick="resetVehicleImage()">
                                                Reset
                                            </button>
                                        </div>
                                        <small class="form-text text-muted d-block text-center mt-2">
                                            Recommended size: 800x600 pixels. Max file size: 5MB
                                        </small>
                                    </div>

                                    <div class="row">
                                        <div class="col-md-6">
                                            <!-- Brand -->
                                            <div class="mb-3">
                                                <label class="form-label">Brand</label>
                                                <input type="text" name="brand" value="<%= brand%>" class="form-control" required>
                                            </div>

                                            <!-- Model -->
                                            <div class="mb-3">
                                                <label class="form-label">Model</label>
                                                <input type="text" name="model" value="<%= model%>" class="form-control" required>
                                            </div>

                                            <!-- Manufacturing Year -->
                                            <div class="mb-3">
                                                <label class="form-label">Manufacturing Year</label>
                                                <input type="number" name="manufacturingYear" value="<%= year%>" class="form-control" required>
                                            </div>

                                            <!-- Availability -->
                                            <div class="mb-3">
                                                <label class="form-label">Availability</label>
                                                <select name="availability" class="form-select" required>
                                                    <option value="1" <%= availability ? "selected" : ""%>>Available</option>
                                                    <option value="0" <%= !availability ? "selected" : ""%>>Rented</option>
                                                    <option value="2" <%= !availability ? "selected" : ""%>>Unavailable</option>
                                                </select>
                                            </div>

                                            <!-- Fuel Type -->
                                            <div class="mb-3">
                                                <label class="form-label">Fuel Type</label>
                                                <select name="fuelType" class="form-select" required>
                                                    <option value="Petrol" <%= fuelType == "Petrol" ? "selected" : ""%>>Petrol</option>
                                                    <option value="Diesel" <%= fuelType == "Diesel" ? "selected" : ""%>>Diesel</option>
                                                    <option value="Electric" <%= fuelType == "Electric" ? "selected" : ""%>>Electric</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <!-- Category -->
                                            <div class="mb-3">
                                                <label class="form-label">Category</label>
                                                <input type="text" name="category" value="<%= category%>" class="form-control" required>
                                            </div>

                                            <!-- Mileage -->
                                            <div class="mb-3">
                                                <label class="form-label">Mileage</label>
                                                <input type="number" name="mileage" value="<%= mileage%>" class="form-control" required>
                                            </div>

                                            <!-- Transmission -->
                                            <div class="mb-3">
                                                <label class="form-label">Transmission</label>
                                                <select name="transmission" class="form-select" required>
                                                    <option value="Automatic" <%= transmission == "Automatic" ? "selected" : ""%>>Automatic</option>
                                                    <option value="Manual" <%= transmission == "Manual" ? "selected" : ""%>>Manual</option>
                                                </select>
                                            </div>

                                            <!-- Rate Per Day -->
                                            <div class="mb-3">
                                                <label class="form-label">Rate Per Day</label>
                                                <div class="input-group">
                                                    <span class="input-group-text">RM</span>
                                                    <input type="number" step="0.01" name="ratePerDay" value="<%= rate%>" class="form-control" required>
                                                </div>
                                            </div>

                                            <!-- Registration No -->
                                            <div class="mb-3">
                                                <label class="form-label">Registration No</label>
                                                <input type="text" name="registrationNo" value="<%= registrationNo%>" class="form-control" required>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Action Buttons -->
                                    <div class="row mt-4">
                                        <div class="col-12">
                                            <div class="d-flex gap-2">
                                                <button type="submit" class="btn btn-primary">
                                                    <i class="fas fa-save me-2"></i>Update Vehicle
                                                </button>
                                                <a href="vehicleManagement.jsp" class="btn btn-secondary">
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
        <script>
                                                        function previewImage(input) {
                                                            if (input.files && input.files[0]) {
                                                                const reader = new FileReader();
                                                                reader.onload = function (e) {
                                                                    document.getElementById('vehiclePreview').src = e.target.result;
                                                                }
                                                                reader.readAsDataURL(input.files[0]);
                                                            }
                                                        }

                                                        function resetVehicleImage() {
                                                            document.getElementById('vehicleImage').value = '';
                                                            document.getElementById('vehiclePreview').src = '<%= request.getContextPath()%>/<%= vehicleImagePath != null && !vehicleImagePath.isEmpty()
                                                                    ? vehicleImagePath
                                                                    : "/images/vehicles/default_vehicle.jpg"%>';
                                                                        }
        </script>
    </body>
</html>

