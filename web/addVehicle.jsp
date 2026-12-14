<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<%
    String message = ""; // Variable to store success or error message
    // Handle form submission to add vehicle
    if (request.getMethod().equalsIgnoreCase("POST")) {
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        String category = request.getParameter("category");
        String fuelType = request.getParameter("fuelType");
        String transmission = request.getParameter("transmission");
        int year = Integer.parseInt(request.getParameter("year"));
        double ratePerDay = Double.parseDouble(request.getParameter("ratePerDay"));
        int mileage = Integer.parseInt(request.getParameter("mileage"));
        String registrationNo = request.getParameter("registrationNo");
        int availability = Integer.parseInt(request.getParameter("availability"));

        try (Connection conn = DBConnection.getConnection()) {
            // Check if the vehicle already exists using the registration number
            String checkSql = "SELECT * FROM vehicles WHERE registrationNo = ?";
            PreparedStatement psCheck = conn.prepareStatement(checkSql);
            psCheck.setString(1, registrationNo);
            ResultSet rs = psCheck.executeQuery();

            if (rs.next()) {
                // If the registration number already exists
                message = "Error: Vehicle with this registration number already exists.";
            } else {
                // If vehicle doesn't exist, insert the new vehicle
                String sql = "INSERT INTO vehicles (brand, model, category, fuelType, transmissionType, manufacturingYear, ratePerDay, mileage, registrationNo, availability) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement psInsert = conn.prepareStatement(sql);
                psInsert.setString(1, brand);
                psInsert.setString(2, model);
                psInsert.setString(3, category);
                psInsert.setString(4, fuelType);
                psInsert.setString(5, transmission);
                psInsert.setInt(6, year);
                psInsert.setDouble(7, ratePerDay);
                psInsert.setInt(8, mileage);
                psInsert.setString(9, registrationNo);
                psInsert.setInt(10, availability);

                int rowsAffected = psInsert.executeUpdate();
                if (rowsAffected > 0) {
                    message = "Vehicle successfully added!";
                    // Redirect to the vehicle management page with success message
                    request.setAttribute("message", message);
                    response.sendRedirect("vehicleManagement.jsp"); // Redirects to vehicle management with the success message
                } else {
                    message = "Error: Could not add the vehicle.";
                }
            }
        } catch (SQLException e) {
            message = "Error: " + e.getMessage();
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Add Vehicle</title>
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
                                <h2>Add New Vehicle</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="vehicles">Vehicle Management</a></li>
                                        <li class="breadcrumb-item active">Add Vehicle</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Add Vehicle Form -->
                        <div class="card">
                            <div class="card-body">
                                <form method="post" action="addVehicle.jsp" class="needs-validation" novalidate>
                                    <div class="row">
                                        <div class="col-md-6">
                                            <div class="mb-3">
                                                <label class="form-label">Brand</label>
                                                <input type="text" name="brand" class="form-control" required>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Model</label>
                                                <input type="text" name="model" class="form-control" required>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Category</label>
                                                <select name="category" class="form-select" required>
                                                    <option value="Hatchback">Hatchback</option>
                                                    <option value="Sedan">Sedan</option>
                                                    <option value="SUV">SUV</option>
                                                    <option value="Van">Van</option>
                                                    <option value="Truck">Truck</option>
                                                </select>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Fuel Type</label>
                                                <select name="fuelType" class="form-select" required>
                                                    <option value="Petrol">Petrol</option>
                                                    <option value="Diesel">Diesel</option>
                                                    <option value="Electric">Electric</option>
                                                </select>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Transmission</label>
                                                <select name="transmission" class="form-select" required>
                                                    <option value="Automatic">Automatic</option>
                                                    <option value="Manual">Manual</option>
                                                </select>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Manufacturing Year</label>
                                                <input type="number" name="year" class="form-control" required>
                                            </div>
                                        </div>

                                        <div class="col-md-6">  
                                            <div class="mb-3">
                                                <label class="form-label">Rate Per Day (RM)</label>
                                                <input type="number" step="0.01" name="ratePerDay" class="form-control" required>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Mileage (km)</label>
                                                <input type="number" name="mileage" class="form-control" required>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Registration No</label>
                                                <input type="text" name="registrationNo" class="form-control" required>
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label">Availability</label>
                                                <select name="availability" class="form-select" required>
                                                    <option value="1">Available</option>
                                                    <option value="0">Rented</option>
                                                    <option value="2">Unavailable</option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="row mt-4">
                                        <div class="col-12">
                                            <div class="d-flex justify-content-end gap-2">
                                                <a href="vehicles" class="btn btn-secondary">
                                                    <i class="fas fa-times"></i> Cancel
                                                </a>
                                                <button type="submit" class="btn btn-success">
                                                    <i class="fas fa-plus"></i> Add Vehicle
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </form>

                                <% if (!message.isEmpty()) {%>
                                <div class="alert alert-info mt-3" role="alert">
                                    <%= message%>
                                </div>
                                <% }%>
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

        <!-- Form Validation Script -->
        <script>
            // Form validation
            (function () {
                'use strict'
                var forms = document.querySelectorAll('.needs-validation')
                Array.prototype.slice.call(forms).forEach(function (form) {
                    form.addEventListener('submit', function (event) {
                        if (!form.checkValidity()) {
                            event.preventDefault()
                            event.stopPropagation()
                        }
                        form.classList.add('was-validated')
                    }, false)
                })
            })()
        </script>
    </body>
</html>