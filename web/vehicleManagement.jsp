<%-- 
    Document   : vehicleManagement
    Created on : 11 May 2025, 5:02:07 pm
    Author     : user
--%>

<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Vehicle Management</title>
        <style>
            .no-results {
                display: none;
                margin-top: 1rem;
            }
            .no-results.active {
                display: block;
            }
            .vehicle-row.hidden {
                display: none;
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
                        <h2 class="mb-4">Vehicle Management</h2>

                        <!-- Search and Filter Form -->
                        <div class="row g-3 mb-4">
                            <div class="col-md-4">
                                <input type="text" id="searchInput" class="form-control" placeholder="Search by model, brand, reg no">
                            </div>
                            <div class="col-md-3">
                                <select id="availabilityFilter" class="form-select">
                                    <option value="all">All</option>
                                    <option value="1">Available</option>
                                    <option value="0">Rented</option>
                                    <option value="2">Unavailable</option>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <button type="button" id="searchButton" class="btn btn-primary">
                                    <i class="fas fa-search"></i> Search
                                </button>
                            </div>
                            <div class="col-md-3">
                                <a href="addVehicle.jsp" class="btn btn-success">
                                    <i class="fas fa-plus"></i> Add New Vehicle
                                </a>
                            </div>
                        </div>

                        <!-- Messages -->
                        <c:if test="${not empty message}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                ${message}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>

                        <c:if test="${not empty error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                ${error}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>

                        <!-- Vehicles Table -->
                        <div class="table-responsive">
                            <table class="table table-bordered table-hover">
                                <thead class="table-light">
                                    <tr>
                                        <th>ID</th>
                                        <th>Model</th>
                                        <th>Brand</th>
                                        <th>Year</th>
                                        <th>Rate/Day</th>
                                        <th>Status</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody id="vehicleTableBody">
                                    <%
                                        try (Connection conn = DBConnection.getConnection()) {
                                            String sql = "SELECT vehicleID, model, brand, manufacturingYear, ratePerDay, availability, registrationNo FROM vehicles WHERE isDeleted = '0'";
                                            PreparedStatement ps = conn.prepareStatement(sql);
                                            ResultSet rs = ps.executeQuery();

                                            while (rs.next()) {
                                                String availabilityStatus;
                                                int availability = rs.getInt("availability");
                                                if (availability == 1) {
                                                    availabilityStatus = "Available";
                                                } else if (availability == 0) {
                                                    availabilityStatus = "Rented";
                                                } else if (availability == 2) {
                                                    availabilityStatus = "Unavailable";
                                                } else {
                                                    availabilityStatus = "Unknown";
                                                }

                                                String badgeClass;
                                                if (availability == 1) {
                                                    badgeClass = "bg-success";  // Available (Green)
                                                } else if (availability == 0) {
                                                    badgeClass = "bg-danger";   // Rented (Red)
                                                } else if (availability == 2) {
                                                    badgeClass = "bg-warning";  // Unavailable (Yellow)
                                                } else {
                                                    badgeClass = "bg-secondary";  // Unknown (Gray)
                                                }
                                    %>
                                    <tr class="vehicle-row" 
                                        data-model="<%= rs.getString("model").toLowerCase()%>" 
                                        data-brand="<%= rs.getString("brand").toLowerCase()%>" 
                                        data-regno="<%= rs.getString("registrationNo") != null ? rs.getString("registrationNo").toLowerCase() : ""%>"
                                        data-availability="<%= rs.getInt("availability")%>">
                                        <td><%= rs.getInt("vehicleID")%></td>
                                        <td><%= rs.getString("model")%></td>
                                        <td><%= rs.getString("brand")%></td>
                                        <td><%= rs.getInt("manufacturingYear")%></td>
                                        <td>RM <%= String.format("%.2f", rs.getDouble("ratePerDay"))%></td>
                                        <td>
                                            <span class="badge <%= badgeClass%>"><%= availabilityStatus%></span>
                                        </td>   
                                        <td>
                                            <div class="btn-group" role="group">
                                                <a href="viewVehicle.jsp?id=<%= rs.getInt("vehicleID")%>" class="btn btn-info btn-sm" title="View Details">
                                                    <i class="fas fa-eye"></i>
                                                </a>
                                                <a href="editVehicle.jsp?id=<%= rs.getInt("vehicleID")%>" class="btn btn-warning btn-sm" title="Edit Vehicle">
                                                    <i class="fas fa-edit"></i>
                                                </a>
                                                <a href="deleteVehicle.jsp?id=<%= rs.getInt("vehicleID")%>" class="btn btn-danger btn-sm" 
                                                   onclick="return confirm('Are you sure you want to delete this vehicle?')" title="Delete Vehicle">
                                                    <i class="fas fa-trash"></i>
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                    <%
                                        }
                                    } catch (SQLException e) {
                                        e.printStackTrace();
                                    %>
                                <div class="alert alert-danger" role="alert">
                                    Error fetching vehicles: <%= e.getMessage()%>
                                </div>
                                <%
                                    }
                                %>
                                </tbody>
                            </table>
                        </div>

                        <!-- No Results Message -->
                        <div id="noResultsMessage" class="alert alert-info no-results" role="alert">
                            No vehicles found matching your criteria.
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
                                                       document.addEventListener('DOMContentLoaded', function () {
                                                           const searchInput = document.getElementById('searchInput');
                                                           const availabilityFilter = document.getElementById('availabilityFilter');
                                                           const searchButton = document.getElementById('searchButton');
                                                           const vehicleRows = document.querySelectorAll('.vehicle-row');
                                                           const noResultsMessage = document.getElementById('noResultsMessage');

                                                           function filterVehicles() {
                                                               const searchText = searchInput.value.toLowerCase().trim();
                                                               const availability = availabilityFilter.value;
                                                               let visibleRows = 0;

                                                               vehicleRows.forEach(row => {
                                                                   const model = row.getAttribute('data-model');
                                                                   const brand = row.getAttribute('data-brand');
                                                                   const regNo = row.getAttribute('data-regno');
                                                                   const rowAvailability = row.getAttribute('data-availability');

                                                                   // Check search criteria
                                                                   const matchesSearch = !searchText ||
                                                                           model.includes(searchText) ||
                                                                           brand.includes(searchText) ||
                                                                           regNo.includes(searchText);

                                                                   // Check availability criteria
                                                                   const matchesAvailability = availability === 'all' ||
                                                                           rowAvailability === availability;

                                                                   if (matchesSearch && matchesAvailability) {
                                                                       row.classList.remove('hidden');
                                                                       visibleRows++;
                                                                   } else {
                                                                       row.classList.add('hidden');
                                                                   }
                                                               });

                                                               // Toggle no results message
                                                               noResultsMessage.classList.toggle('active', visibleRows === 0);
                                                           }

                                                           // Event listeners
                                                           searchInput.addEventListener('input', filterVehicles);
                                                           availabilityFilter.addEventListener('change', filterVehicles);
                                                           searchButton.addEventListener('click', filterVehicles);

                                                           // Initial filter
                                                           filterVehicles();
                                                       });
        </script>
    </body>
</html>