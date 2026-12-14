<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.model.Booking"%>
<%@ page import="com.vehiclerental.model.Vehicle"%>
<%@ page import="com.vehiclerental.db.Client"%>
<%@ page import="com.vehiclerental.model.Payment"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.util.Date"%>
<%@ page import="java.text.DecimalFormat"%>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - View Booking</title>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
        <style>
            .card {
                background-color: #fff;
                border-radius: 8px;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
                margin-bottom: 1.5rem;
            }
            .card-body {
                padding: 1.5rem;
            }
            .card-title {
                font-size: 1.4rem;
                color: #333;
                margin-bottom: 1.5rem;
                padding-bottom: 0.75rem;
                border-bottom: 2px solid #e0e0e0;
            }
            .detail-item {
                margin-bottom: 1rem;
                font-size: 1rem;
                color: #555;
                line-height: 1.5;
            }
            .detail-item strong {
                color: #333;
                font-weight: 600;
            }
            .status-badge {
                display: inline-block;
                padding: 0.4rem 0.8rem;
                border-radius: 20px;
                font-size: 0.9rem;
                font-weight: 600;
                text-transform: uppercase;
            }
            .status-Confirmed {
                background-color: #d4edda;
                color: #155724;
            }
            .status-Pending {
                background-color: #fff3cd;
                color: #856404;
            }
            .status-Cancelled {
                background-color: #f8d7da;
                color: #721c24;
            }
            .status-Completed {
                background-color: #cce5ff;
                color: #004085;
            }
            .status-Failed {
                background-color: #f8d7da;
                color: #721c24;
            }
            .vehicle-image {
                max-width: 100%;
                height: auto;
                border-radius: 8px;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            }
            .no-image {
                text-align: center;
                color: #6c757d;
                padding: 2rem;
                background-color: #f8f9fa;
                border-radius: 8px;
                width: 100%;
            }
            .action-btn {
                display: flex;
                align-items: center;
                padding: 0.75rem 1rem;
                border: none;
                border-radius: 6px;
                font-weight: 500;
                text-decoration: none;
                transition: all 0.2s ease;
                cursor: pointer;
                width: 100%;
                margin-bottom: 0.5rem;
            }
            .action-btn i {
                margin-right: 0.75rem;
                font-size: 1.1rem;
            }
            .action-btn.edit {
                background-color: #fff3cd;
                color: #856404;
            }
            .action-btn.edit:hover {
                background-color: #ffeeba;
            }
            .action-btn.print {
                background-color: #e2e3e5;
                color: #383d41;
            }
            .action-btn.print:hover {
                background-color: #d6d8db;
            }
            .timestamp {
                text-align: right;
                font-size: 0.9rem;
                color: #7f8c8d;
                margin-top: 1rem;
            }
            .form-select {
                width: 100%;
                padding: 0.75rem 1rem;
                border: 1px solid #ced4da;
                border-radius: 6px;
                font-size: 1rem;
                color: #495057;
                background-color: #fff;
                cursor: pointer;
                transition: border-color 0.15s ease-in-out;
            }
            .btn-update {
                margin-top: 1rem;
                padding: 0.75rem 1rem;
                background-color: #007bff;
                color: #fff;
                border: none;
                border-radius: 6px;
                font-weight: 500;
                cursor: pointer;
                transition: background-color 0.15s ease-in-out;
                width: 100%;
            }
            .btn-update:hover {
                background-color: #0056b3;
            }
            .action-section {
                margin-bottom: 2rem;
            }
            .action-section h4 {
                margin-bottom: 1rem;
            }
            .btn-payment-action {
                padding: 0.75rem 1rem;
                border-radius: 6px;
                font-weight: 500;
                width: 100%;
                margin-bottom: 0.5rem;
                display: flex;
                align-items: center;
                justify-content: center;
            }
            .btn-payment-action i {
                margin-right: 0.75rem;
            }
            .btn-payment-action.confirm {
                background-color: #28a745;
                color: #fff;
            }
            .btn-payment-action.confirm:hover {
                background-color: #218838;
            }
            .btn-payment-action.complete {
                background-color: #17a2b8;
                color: #fff;
            }
            .btn-payment-action.complete:hover {
                background-color: #138496;
            }
            .btn-payment-action.disabled {
                background-color: #6c757d;
                color: #fff;
                cursor: not-allowed;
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
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h2>Booking Details</h2>
                            <a href="admin-bookings.jsp" class="btn btn-primary">
                                <i class="fas fa-arrow-left"></i> Back to Bookings
                            </a>
                        </div>

                        <%
                            Logger logger = Logger.getLogger("admin-view-booking.jsp");
                            String bookingId = request.getParameter("id");
                            String message = request.getParameter("message");
                            AdminOperation adminOp = new AdminOperation();
                            Booking booking = null;
                            Vehicle vehicle = null;
                            Client client = null;
                            Payment payment = null;
                            String errorMessage = null;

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

                        <% if (message != null && !message.trim().isEmpty()) {%>
                        <div class="alert alert-success alert-dismissible fade show" role="alert">
                            <i class="fas fa-check-circle me-2"></i><%= message%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <% } %>

                        <% if (errorMessage != null) {%>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <% } %>

                        <% if (booking != null) {%>
                        <div class="card">
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-8">
                                        <h3 class="card-title">Booking Information</h3>
                                        <div class="detail-item"><strong>Booking ID:</strong> <%= booking.getBookingId()%></div>
                                        <div class="detail-item"><strong>Booking Date:</strong> <%= booking.getBookingDate()%></div>
                                        <div class="detail-item"><strong>Start Date:</strong> <%= booking.getBookingStartDate()%></div>
                                        <div class="detail-item"><strong>End Date:</strong> <%= booking.getBookingEndDate()%></div>
                                        <div class="detail-item"><strong>Total Cost:</strong> RM <%= new DecimalFormat("#,##0.00").format(Double.parseDouble(booking.getTotalCost()))%></div>
                                        <div class="detail-item"><strong>Status:</strong> <span class="status-badge status-<%= booking.getBookingStatus()%>"><%= booking.getBookingStatus()%></span></div>
                                    </div>
                                    <div class="col-md-4">
                                        <% if (vehicle != null && vehicle.getVehicleImagePath() != null && !vehicle.getVehicleImagePath().isEmpty()) {%>
                                        <img src="${pageContext.request.contextPath}/<%= vehicle.getVehicleImagePath()%>" 
                                             alt="<%= vehicle.getVehicleBrand()%> <%= vehicle.getVehicleModel()%>" 
                                             class="vehicle-image">
                                        <% } else { %>
                                        <div class="no-image">
                                            <i class="fas fa-car fa-3x mb-3"></i>
                                            <p>No vehicle image available</p>
                                        </div>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-6">
                                <div class="card">
                                    <div class="card-body">
                                        <h3 class="card-title">Client Information</h3>
                                        <% if (client != null) {%>
                                        <div class="detail-item"><strong>Client ID:</strong> <%= client.getClientID()%></div>
                                        <div class="detail-item"><strong>Name:</strong> <%= client.getName()%></div>
                                        <div class="detail-item"><strong>Email:</strong> <%= client.getEmail()%></div>
                                        <div class="detail-item"><strong>Phone:</strong> <%= client.getPhoneNumber()%></div>
                                        <% } else { %>
                                        <div class="alert alert-warning">
                                            Client information not available.
                                        </div>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="card">
                                    <div class="card-body">
                                        <h3 class="card-title">Vehicle Information</h3>
                                        <% if (vehicle != null) {%>
                                        <div class="detail-item"><strong>Vehicle ID:</strong> <%= vehicle.getVehicleId()%></div>
                                        <div class="detail-item"><strong>Brand:</strong> <%= vehicle.getVehicleBrand()%></div>
                                        <div class="detail-item"><strong>Model:</strong> <%= vehicle.getVehicleModel()%></div>
                                        <div class="detail-item"><strong>Year:</strong> <%= vehicle.getVehicleYear()%></div>
                                        <div class="detail-item"><strong>Type:</strong> <%= vehicle.getVehicleCategory()%></div>
                                        <div class="detail-item"><strong>License Plate:</strong> <%= vehicle.getVehicleRegistrationNo()%></div>
                                        <div class="detail-item"><strong>Rental Rate:</strong> RM <%= new DecimalFormat("#,##0.00").format(Double.parseDouble(vehicle.getVehicleRatePerDay()))%></div>
                                        <% } else { %>
                                        <div class="alert alert-warning">
                                            Vehicle information not available.
                                        </div>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-8">
                                <div class="card">
                                    <div class="card-body">
                                        <h3 class="card-title">Payment Information</h3>
                                        <% if (payment != null) {%>
                                        <div class="detail-item"><strong>Payment ID:</strong> <%= payment.getPaymentID()%></div>
                                        <div class="detail-item"><strong>Payment Type:</strong> <%= payment.getPaymentType() != null ? payment.getPaymentType() : "N/A"%></div>
                                        <div class="detail-item"><strong>Amount:</strong> RM <%= new DecimalFormat("#,##0.00").format(payment.getAmount())%></div>
                                        <div class="detail-item">
                                            <strong>Payment Status:</strong>
                                            <span class="status-badge status-<%= payment.getPaymentStatus()%>"><%= payment.getPaymentStatus()%></span>
                                        </div>
                                        <div class="detail-item"><strong>Payment Date:</strong> <%= payment.getPaymentDate() != null ? payment.getPaymentDate() : "N/A"%></div>
                                        <div class="detail-item"><strong>Invoice Number:</strong> <%= payment.getInvoiceNumber() != null ? payment.getInvoiceNumber() : "N/A"%></div>
                                        <div class="detail-item"><strong>Handled By:</strong> <%= payment.getHandledBy() != null ? payment.getHandledBy() : "N/A"%></div>
                                        <% if (payment.getProofOfPayment() != null && !payment.getProofOfPayment().isEmpty()) {%>
                                        <div class="detail-item">
                                            <strong>Proof of Payment:</strong>
                                            <button class="action-btn print" onclick="window.open('${pageContext.request.contextPath}/<%= payment.getProofOfPayment()%>', '_blank')">
                                                <i class="fas fa-file-pdf"></i> View Proof
                                            </button>
                                        </div>
                                        <% } else { %>
                                        <div class="detail-item"><strong>Proof of Payment:</strong> Not submitted yet</div>
                                        <% } %>
                                        <% } else { %>
                                        <div class="alert alert-warning">
                                            Payment information not available.
                                        </div>
                                        <% }%>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="card">
                                    <div class="card-body">
                                        <h3 class="card-title">Booking Actions</h3>
                                        <div class="action-section">
                                            <h4 class="h5 mb-3">Change Booking Status</h4>
                                            <select class="form-select" id="bookingStatus">
                                                <option value="Pending" <%= "Pending".equals(booking.getBookingStatus()) ? "selected" : ""%>>Pending</option>
                                                <option value="Confirmed" <%= "Confirmed".equals(booking.getBookingStatus()) ? "selected" : ""%>>Confirmed</option>
                                                <option value="Cancelled" <%= "Cancelled".equals(booking.getBookingStatus()) ? "selected" : ""%>>Cancelled</option>
                                                <option value="Completed" <%= "Completed".equals(booking.getBookingStatus()) ? "selected" : ""%>>Completed</option>
                                            </select>
                                            <button class="btn-update" onclick="updateBookingStatus('<%= booking.getBookingId()%>')">
                                                <i class="fas fa-sync-alt"></i> Update Status
                                            </button>
                                        </div>
                                        <% if (payment != null) { %>
                                        <div class="action-section">
                                            <h4 class="h5 mb-3">Payment Actions</h4>
                                            <% if ("Pending".equals(payment.getPaymentStatus())) {%>
                                            <form action="${pageContext.request.contextPath}/UpdatePaymentStatus" method="post">
                                                <input type="hidden" name="paymentId" value="<%= payment.getPaymentID()%>">
                                                <input type="hidden" name="paymentStatus" value="Confirmed">
                                                <button type="submit" class="btn-payment-action confirm" title="Mark as Confirmed" onclick="return confirm('Are you sure you want to mark payment <%= payment.getPaymentID()%> as Confirmed?')">
                                                    <i class="fas fa-check"></i> Mark as Confirmed
                                                </button>
                                            </form>
                                            <% } else if ("Confirmed".equals(payment.getPaymentStatus())) {%>
                                            <form action="${pageContext.request.contextPath}/UpdatePaymentStatus" method="post">
                                                <input type="hidden" name="paymentId" value="<%= payment.getPaymentID()%>">
                                                <input type="hidden" name="paymentStatus" value="Completed">
                                                <button type="submit" class="btn-payment-action complete" title="Mark as Completed" onclick="return confirm('Are you sure you want to mark payment <%= payment.getPaymentID()%> as Completed?')">
                                                    <i class="fas fa-check-double"></i> Mark as Completed
                                                </button>
                                            </form>
                                            <% } else if ("Completed".equals(payment.getPaymentStatus())) { %>
                                            <button class="btn-payment-action disabled" disabled title="Payment Completed">
                                                <i class="fas fa-check-double"></i> Payment Completed
                                            </button>
                                            <% } %>
                                        </div>
                                        <% }%>
                                        <div class="action-section">
                                            <h4 class="h5 mb-3">Other Actions</h4>
                                            <button class="action-btn edit" onclick="window.location.href = 'edit-booking.jsp?id=<%= booking.getBookingId()%>'">
                                                <i class="fas fa-edit"></i> Edit Booking Details
                                            </button>
                                            <button class="action-btn print" onclick="window.print()">
                                                <i class="fas fa-print"></i> Print Booking Details
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="timestamp">
                            Last updated: <%= new SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new Date())%>
                        </div>
                        <% } else { %>
                        <div class="alert alert-info">
                            <i class="fas fa-info-circle me-2"></i>No booking details to display.
                        </div>
                        <% }%>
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
                                                    function updateBookingStatus(bookingId) {
                                                        const newStatus = document.getElementById('bookingStatus').value;
                                                        const currentStatus = document.querySelector('.status-badge').textContent;

                                                        if (newStatus === currentStatus) {
                                                            alert('Booking status is already set to ' + newStatus);
                                                            return;
                                                        }

                                                        if (confirm('Are you sure you want to change the booking status from ' + currentStatus + ' to ' + newStatus + '?')) {
                                                            // Show loading state
                                                            const updateButton = document.querySelector('.btn-update');
                                                            const originalText = updateButton.innerHTML;
                                                            updateButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Updating...';
                                                            updateButton.disabled = true;

                                                            fetch('update-booking-status.jsp', {
                                                                method: 'POST',
                                                                headers: {
                                                                    'Content-Type': 'application/x-www-form-urlencoded',
                                                                },
                                                                body: 'bookingId=' + bookingId + '&status=' + newStatus
                                                            })
                                                                    .then(response => response.json())
                                                                    .then(data => {
                                                                        if (data.success) {
                                                                            // Update the status badge immediately
                                                                            const statusBadge = document.querySelector('.status-badge');
                                                                            statusBadge.className = 'status-badge status-' + newStatus;
                                                                            statusBadge.textContent = newStatus;
                                                                            // Reload the page to show the message
                                                                            window.location.href = 'admin-view-booking.jsp?id=' + bookingId + '&message=' + encodeURIComponent(data.message);
                                                                        } else {
                                                                            alert(data.message);
                                                                            // Reset the select to current status
                                                                            document.getElementById('bookingStatus').value = currentStatus;
                                                                        }
                                                                    })
                                                                    .catch(error => {
                                                                        console.error('Error:', error);
                                                                        alert('Error updating booking status. Please try again.');
                                                                        // Reset the select to current status
                                                                        document.getElementById('bookingStatus').value = currentStatus;
                                                                    })
                                                                    .finally(() => {
                                                                        // Reset button state
                                                                        updateButton.innerHTML = originalText;
                                                                        updateButton.disabled = false;
                                                                    });
                                                        }
                                                    }
        </script>
    </body>
</html>