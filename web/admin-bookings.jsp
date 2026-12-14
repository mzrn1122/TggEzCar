<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" buffer="16kb" autoFlush="true" %>
<%@ page import="com.vehiclerental.model.Booking"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.model.Payment"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.text.DecimalFormat"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Booking Management</title>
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
                        <h2 class="mb-4">Booking Management</h2>

                        <!-- Search and Filter Form -->
                        <form id="filterForm" class="row g-3 mb-4">
                            <div class="col-md-4">
                                <input type="text" id="searchInput" name="search" value="${param.search}" class="form-control" placeholder="Search by booking ID, client ID, vehicle ID">
                            </div>
                            <div class="col-md-3">
                                <select id="statusFilter" name="status" class="form-select">
                                    <option value="" ${empty param.status ? 'selected' : ''}>All Status</option>
                                    <option value="Pending" ${param.status == 'Pending' ? 'selected' : ''}>Pending</option>
                                    <option value="Confirmed" ${param.status == 'Confirmed' ? 'selected' : ''}>Confirmed</option>
                                    <option value="Completed" ${param.status == 'Completed' ? 'selected' : ''}>Completed</option>
                                    <option value="Cancelled" ${param.status == 'Cancelled' ? 'selected' : ''}>Cancelled</option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <a href="admin-create-booking.jsp" class="btn btn-success">
                                    <i class="fas fa-plus"></i> New Booking
                                </a>
                            </div>
                        </form>

                        <!-- Messages -->
                        <c:if test="${not empty sessionScope.successMessage}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <i class="fas fa-check-circle me-2"></i>${sessionScope.successMessage}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                            <c:remove var="successMessage" scope="session"/>
                        </c:if>

                        <c:if test="${not empty sessionScope.errorMessage}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <i class="fas fa-exclamation-circle me-2"></i>${sessionScope.errorMessage}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                            <c:remove var="errorMessage" scope="session"/>
                        </c:if>

                        <!-- Bookings Table -->
                        <div class="table-responsive">
                            <table id="bookingsTable" class="table table-bordered table-hover">
                                <thead class="table-light">
                                    <tr>
                                        <th>Booking ID</th>
                                        <th>Client ID</th>
                                        <th>Vehicle ID</th>
                                        <th>Start Date</th>
                                        <th>End Date</th>
                                        <th>Total Cost</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        AdminOperation adminOp = new AdminOperation();
                                        List<Booking> bookings = new ArrayList<>();
                                        try {
                                            bookings = adminOp.getAllBookingDetails();
                                            if (bookings != null && !bookings.isEmpty()) {
                                                for (Booking booking : bookings) {
                                    %>
                                    <tr style="cursor: pointer;" onclick="window.location = 'admin-view-booking.jsp?id=<%= booking.getBookingId()%>'">
                                        <td><%= booking.getBookingId()%></td>
                                        <td><%= booking.getClientId()%></td>
                                        <td><%= booking.getVehicleId()%></td>
                                        <td><%= booking.getBookingStartDate()%></td>
                                        <td><%= booking.getBookingEndDate()%></td>
                                        <td>RM <%= new DecimalFormat("#,##0.00").format(Double.parseDouble(booking.getTotalCost()))%></td>
                                        <td>
                                            <span class="badge bg-<%=booking.getBookingStatus().equals("Pending") ? "warning"
                                                    : booking.getBookingStatus().equals("Confirmed") ? "info"
                                                    : booking.getBookingStatus().equals("Completed") ? "success"
                                                    : "danger"%>">
                                                <%= booking.getBookingStatus()%>
                                            </span>
                                        </td>
                                    </tr>
                                    <%
                                            }
                                        }
                                    } catch (Exception e) {
                                        String errorMessage = "An error occurred while fetching bookings: " + e.getMessage();
                                        Logger.getLogger(getClass().getName()).log(Level.SEVERE, "Error fetching bookings", e);
                                        session.setAttribute("errorMessage", errorMessage);
                                    %>
                                    <tr>
                                        <td colspan="7" class="text-center text-danger">
                                            <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage%>
                                        </td>
                                    </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>

                        <!-- No Results Message -->
                        <div id="noResults" class="alert alert-info" role="alert" style="display: none;">
                            <i class="fas fa-info-circle me-2"></i>No bookings found matching your criteria.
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

        <!-- Custom Filtering JavaScript -->
        <script>
                                        $(document).ready(function () {
                                            // Initialize filter elements
                                            const $searchInput = $('#searchInput');
                                            const $statusFilter = $('#statusFilter');
                                            const $bookingsTable = $('#bookingsTable tbody');
                                            const $noResults = $('#noResults');

                                            // Function to apply filters
                                            function applyFilters() {
                                                const searchTerm = $searchInput.val().trim().toLowerCase();
                                                const status = $statusFilter.val();
                                                let hasVisibleRows = false;

                                                // Iterate through each table row
                                                $bookingsTable.find('tr').each(function () {
                                                    const $row = $(this);
                                                    const bookingId = $row.find('td:nth-child(1)').text().toLowerCase();
                                                    const clientId = $row.find('td:nth-child(2)').text().toLowerCase();
                                                    const vehicleId = $row.find('td:nth-child(3)').text().toLowerCase();
                                                    const rowStatus = $row.find('td:nth-child(7) .badge').text().trim();

                                                    // Check if row matches search term
                                                    const matchesSearch = !searchTerm ||
                                                            bookingId.includes(searchTerm) ||
                                                            clientId.includes(searchTerm) ||
                                                            vehicleId.includes(searchTerm);

                                                    // Check if row matches status filter
                                                    const matchesStatus = !status || rowStatus === status;

                                                    // Show/hide row based on filters
                                                    if (matchesSearch && matchesStatus) {
                                                        $row.show();
                                                        hasVisibleRows = true;
                                                    } else {
                                                        $row.hide();
                                                    }
                                                });

                                                // Show/hide no results message
                                                $noResults.toggle(!hasVisibleRows);
                                            }

                                            // Event listeners for filter changes
                                            $searchInput.on('input', applyFilters);
                                            $statusFilter.on('change', applyFilters);

                                            // Apply filters on page load to handle pre-filled values
                                            applyFilters();
                                        });
        </script>

        <!-- Dashboard JavaScript -->
        <script src="js/dashboard.js"></script>
    </body>
</html>