<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.model.Booking"%>
<%@ page import="com.vehiclerental.model.Vehicle"%>
<%@ page import="com.vehiclerental.db.Client"%>
<%@ page import="com.vehiclerental.db.Admin"%>
<%@ page import="com.vehiclerental.model.Payment"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.util.Date"%>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Edit Booking</title>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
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
                        <%
                            Logger logger = Logger.getLogger("edit-booking.jsp");
                            String bookingId = request.getParameter("id");
                            AdminOperation adminOp = new AdminOperation();
                            Booking booking = null;
                            Vehicle vehicle = null;
                            Client client = null;
                            Payment payment = null;
                            String errorMessage = null;

                            // Retrieve admin object from session
                            Admin admin = (Admin) session.getAttribute("admin");
                            
                            // Redirect to login if admin not logged in
                            if (admin == null || admin.getAdminID() == null || admin.getAdminID().isEmpty()) {
                                response.sendRedirect("login.jsp?message=Please+log+in+to+edit+bookings.&type=warning");
                                return;
                            }

                            String adminId = admin.getAdminID();
                            logger.log(Level.INFO, "Admin ID: {0}", adminId);

                            if (bookingId != null && !bookingId.trim().isEmpty()) {
                                try {
                                    booking = adminOp.getBookingByBookingId(bookingId);
                                    if (booking != null) {
                                        if (booking.getVehicleId() != null && !booking.getVehicleId().isEmpty()) {
                                            vehicle = adminOp.getVehicleById(Integer.parseInt(booking.getVehicleId()));
                                        }
                                        if (booking.getClientId() != null && !booking.getClientId().isEmpty()) {
                                            client = adminOp.getClientDataByClientID(booking.getClientId());
                                        }
                                        payment = adminOp.getPaymentByBookingId(bookingId);
                                    } else {
                                        errorMessage = "Booking with ID " + bookingId + " not found.";
                                    }
                                } catch (Exception e) {
                                    errorMessage = "Error fetching booking details: " + e.getMessage();
                                    logger.log(Level.SEVERE, "Error fetching booking details", e);
                                }
                            } else {
                                errorMessage = "Booking ID not provided.";
                            }
                        %>

                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h2>Edit Booking</h2>
                            <a href="admin-view-booking.jsp?id=<%= bookingId %>" class="btn btn-primary">
                                <i class="fas fa-arrow-left"></i> Back to Booking Details
                            </a>
                        </div>

                        <% if (errorMessage != null) { %>
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage%>
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        <% } %>

                        <% if (booking != null) { %>
                            <form class="card shadow-sm" id="editBookingForm" action="update-booking.jsp" method="POST">
                                <div class="card-body">
                                    <div class="row">
                                        <div class="col-md-6">
                                            <div class="card mb-4">
                                                <div class="card-header bg-light">
                                                    <h5 class="card-title mb-0">Booking Information</h5>
                                                </div>
                                                <div class="card-body">
                                                    <input type="hidden" name="bookingId" value="<%= bookingId %>">
                                                    <input type="hidden" name="adminId" value="<%= adminId %>">
                                                    <div class="mb-3">
                                                        <label class="form-label">Booking ID</label>
                                                        <p class="form-control-plaintext"><%= bookingId %></p>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Booking Date</label>
                                                        <p class="form-control-plaintext"><%= booking.getBookingDate() %></p>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label for="startDate" class="form-label">Start Date</label>
                                                        <input type="date" class="form-control" id="startDate" name="startDate" 
                                                               value="<%= booking.getBookingStartDate() %>" required>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label for="endDate" class="form-label">End Date</label>
                                                        <input type="date" class="form-control" id="endDate" name="endDate" 
                                                               value="<%= booking.getBookingEndDate() %>" required>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label for="totalCost" class="form-label">Total Cost (RM)</label>
                                                        <input type="number" class="form-control" id="totalCost" name="totalCost" 
                                                               value="<%= booking.getTotalCost() %>" step="0.01" required>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card mb-4">
                                                <div class="card-header bg-light">
                                                    <h5 class="card-title mb-0">Client Information</h5>
                                                </div>
                                                <div class="card-body">
                                                    <% if (client != null) { %>
                                                        <div class="mb-3">
                                                            <label class="form-label">Client ID</label>
                                                            <p class="form-control-plaintext"><%= client.getClientID() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Name</label>
                                                            <p class="form-control-plaintext"><%= client.getName() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Email</label>
                                                            <p class="form-control-plaintext"><%= client.getEmail() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Phone</label>
                                                            <p class="form-control-plaintext"><%= client.getPhoneNumber() %></p>
                                                        </div>
                                                    <% } else { %>
                                                        <div class="alert alert-warning mb-0">
                                                            Client information not available.
                                                        </div>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="row">
                                        <div class="col-md-6">
                                            <div class="card mb-4">
                                                <div class="card-header bg-light">
                                                    <h5 class="card-title mb-0">Vehicle Information</h5>
                                                </div>
                                                <div class="card-body">
                                                    <% if (vehicle != null) { %>
                                                        <div class="mb-3">
                                                            <label class="form-label">Vehicle ID</label>
                                                            <p class="form-control-plaintext"><%= vehicle.getVehicleId() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Brand</label>
                                                            <p class="form-control-plaintext"><%= vehicle.getVehicleBrand() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Model</label>
                                                            <p class="form-control-plaintext"><%= vehicle.getVehicleModel() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Year</label>
                                                            <p class="form-control-plaintext"><%= vehicle.getVehicleYear() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Type</label>
                                                            <p class="form-control-plaintext"><%= vehicle.getVehicleCategory() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">License Plate</label>
                                                            <p class="form-control-plaintext"><%= vehicle.getVehicleRegistrationNo() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Rental Rate</label>
                                                            <p class="form-control-plaintext">RM <%= vehicle.getVehicleRatePerDay() %></p>
                                                        </div>
                                                    <% } else { %>
                                                        <div class="alert alert-warning mb-0">
                                                            Vehicle information not available.
                                                        </div>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card mb-4">
                                                <div class="card-header bg-light">
                                                    <h5 class="card-title mb-0">Payment Information</h5>
                                                </div>
                                                <div class="card-body">
                                                    <% if (payment != null) { %>
                                                        <div class="mb-3">
                                                            <label class="form-label">Payment ID</label>
                                                            <p class="form-control-plaintext"><%= payment.getPaymentID() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Payment Type</label>
                                                            <p class="form-control-plaintext"><%= payment.getPaymentType() != null ? payment.getPaymentType() : "N/A" %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Amount</label>
                                                            <p class="form-control-plaintext">RM <%= payment.getAmount() %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Payment Status</label>
                                                            <p class="form-control-plaintext"><%= payment.getPaymentStatus() != null ? payment.getPaymentStatus() : "N/A" %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Payment Date</label>
                                                            <p class="form-control-plaintext"><%= payment.getPaymentDate() != null ? payment.getPaymentDate() : "N/A" %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Invoice Number</label>
                                                            <p class="form-control-plaintext"><%= payment.getInvoiceNumber() != null ? payment.getInvoiceNumber() : "N/A" %></p>
                                                        </div>
                                                        <div class="mb-3">
                                                            <label class="form-label">Handled By</label>
                                                            <p class="form-control-plaintext"><%= payment.getHandledBy() != null ? payment.getHandledBy() : "N/A" %></p>
                                                        </div>
                                                    <% } else { %>
                                                        <div class="alert alert-warning mb-0">
                                                            Payment information not available.
                                                        </div>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="d-flex justify-content-end gap-2 mt-4">
                                        <a href="admin-view-booking.jsp?id=<%= booking.getBookingId() %>" class="btn btn-secondary">
                                            <i class="fas fa-times"></i> Cancel
                                        </a>
                                        <button type="submit" class="btn btn-primary">
                                            <i class="fas fa-save"></i> Save Changes
                                        </button>
                                    </div>
                                </div>
                            </form>
                        <% } else { %>
                            <div class="alert alert-info">
                                <i class="fas fa-info-circle me-2"></i>No booking details to display.
                            </div>
                        <% } %>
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
            document.getElementById('editBookingForm').addEventListener('submit', function(e) {
                e.preventDefault();
                
                const formData = new FormData(this);
                const bookingId = formData.get('bookingId');
                const adminId = formData.get('adminId');
                const startDate = formData.get('startDate');
                const endDate = formData.get('endDate');
                const totalCost = formData.get('totalCost');
                
                // Validate all required fields
                if (!bookingId || !adminId || !startDate || !endDate || !totalCost) {
                    alert("All fields are required. Please ensure you are logged in as admin.");
                    return false;
                }
                
                // Validate dates
                const start = new Date(startDate);
                const end = new Date(endDate);
                if (start > end) {
                    alert("Start date must be before or on the end date");
                    return false;
                }
                
                // Show loading state
                const submitButton = this.querySelector('button[type="submit"]');
                const originalText = submitButton.innerHTML;
                submitButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Saving...';
                submitButton.disabled = true;
                
                // Submit form data
                fetch('update-booking.jsp', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: new URLSearchParams(formData)
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        window.location.href = 'admin-view-booking.jsp?id=' + bookingId + '&message=' + encodeURIComponent(data.message);
                    } else {
                        alert(data.message);
                        submitButton.innerHTML = originalText;
                        submitButton.disabled = false;
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Error updating booking. Please try again.');
                    submitButton.innerHTML = originalText;
                    submitButton.disabled = false;
                });
            });

            // Simple date validation
            const startDateInput = document.getElementById('startDate');
            const endDateInput = document.getElementById('endDate');
            const totalCostInput = document.getElementById('totalCost');
            const ratePerDay = <%= vehicle != null ? vehicle.getVehicleRatePerDay() : 0 %>;

            // Update end date minimum when start date changes
            startDateInput.addEventListener('change', function() {
                if (endDateInput.value && endDateInput.value < this.value) {
                    endDateInput.value = this.value;
                }
                calculateTotalCost();
            });

            // Update start date maximum when end date changes
            endDateInput.addEventListener('change', function() {
                if (startDateInput.value && startDateInput.value > this.value) {
                    startDateInput.value = this.value;
                }
                calculateTotalCost();
            });

            function calculateTotalCost() {
                const startDateValue = startDateInput.value;
                const endDateValue = endDateInput.value;

                if (startDateValue && endDateValue) {
                    const startDate = new Date(startDateValue);
                    const endDate = new Date(endDateValue);

                    if (startDate <= endDate) {
                        const timeDifference = endDate.getTime() - startDate.getTime();
                        const numberOfDays = Math.ceil(timeDifference / (1000 * 3600 * 24)) + 1; // Include both start and end date
                        const total = numberOfDays * ratePerDay;
                        totalCostInput.value = total.toFixed(2);
                    } else {
                        totalCostInput.value = "";
                    }
                } else {
                    totalCostInput.value = "";
                }
            }
        </script>
    </body>
</html> 