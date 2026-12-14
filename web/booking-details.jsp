<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="com.vehiclerental.db.DBOperation" %>
<%@ page import="com.vehiclerental.model.Booking, com.vehiclerental.model.Vehicle" %>
<%@ page import="com.vehiclerental.model.Payment, com.vehiclerental.db.Client, com.vehiclerental.db.User" %>
<%@ page import="java.util.logging.Logger, java.util.logging.Level" %>

<%
    Logger logger = Logger.getLogger("booking-details.jsp");
    logger.setLevel(Level.FINE);

    User user = (User) session.getAttribute("user");
    Client client = (Client) session.getAttribute("client");

    if (user == null || client == null || client.getClientID() == null || client.getClientID().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/index.jsp?message=Please+log+in+to+view+booking+details.&type=warning");
        return;
    }

    String bookingId = request.getParameter("bookingId");
    if (bookingId == null || bookingId.trim().isEmpty()) {
        response.sendRedirect("mybooking.jsp?message=Invalid+booking+ID.&type=danger");
        return;
    }

    DBOperation dbOperation = new DBOperation();
    Booking booking = null;
    try {
        booking = dbOperation.getBookingByBookingId(bookingId);
    } catch (Exception e) {
        logger.log(Level.SEVERE, "Error fetching booking with ID: " + bookingId, e);
    }

    if (booking == null || !booking.getClientId().equals(client.getClientID())) {
        response.sendRedirect("mybooking.jsp?message=Unauthorized+access+to+booking.&type=danger");
        return;
    }

    Vehicle vehicle = null;
    Payment payment = null;
    try {
        String vehicleId = booking.getVehicleId();
        if (vehicleId != null && !vehicleId.trim().isEmpty()) {
            vehicle = dbOperation.getVehicleById(Integer.parseInt(vehicleId));
        }
        payment = dbOperation.getPaymentById(bookingId);
    } catch (Exception e) {
        logger.log(Level.SEVERE, "Error fetching vehicle or payment", e);
    }

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat timeSdf = new SimpleDateFormat("hh:mm a z");
    String currentDateTime = sdf.format(new Date()) + " " + timeSdf.format(new Date());
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
        <title>TggEzCar - Booking Details</title>
        <style>
            :root {
                --primary: #D81324;
                --secondary: #0B2154;
                --light: #F2F2F2;
                --dark: #111111;
                --border-radius: 8px;
                --transition: all 0.3s ease;
            }

            body {
                background-color: #f8f9fa;
                font-family: 'Ubuntu', sans-serif;
            }

            .section-title {
                text-align: center;
                margin: 3rem 0 2rem;
            }

            .section-title h6 {
                text-transform: uppercase;
                color: var(--primary);
                margin-bottom: 0.5rem;
            }

            .section-title h1 {
                font-size: 2.25rem;
                font-weight: 600;
                color: var(--dark);
            }

            .booking-details-card {
                background: white;
                border-radius: var(--border-radius);
                padding: 2rem;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
                margin-bottom: 2rem;
            }

            .card-title {
                font-size: 1.25rem;
                color: var(--dark);
                font-weight: 600;
                margin-bottom: 1rem;
                border-bottom: 1px solid var(--light);
                padding-bottom: 0.5rem;
            }

            .info-text {
                font-size: 0.95rem;
                margin-bottom: 0.6rem;
                color: var(--secondary);
            }

            .info-text strong {
                color: var(--dark);
            }

            .vehicle-image {
                width: 100%;
                border-radius: var(--border-radius);
                object-fit: cover;
            }

            .status-badge {
                padding: 0.3rem 0.8rem;
                font-size: 0.85rem;
                font-weight: 600;
                border-radius: 12px;
                display: inline-block;
            }

            .status-Pending {
                background-color: #fff3cd;
                color: #85640a;
            }
            .status-Confirmed {
                background-color: #d1ecf1;
                color: #0c5460;
            }
            .status-Completed {
                background-color: #cce5ff;
                color: #004085;
            }
            .status-Cancelled {
                background-color: #f8d7da;
                color: #721c24;
            }

            .btn-custom {
                border-radius: var(--border-radius);
                padding: 0.6rem 1.5rem;
                font-weight: 600;
                font-size: 1rem;
                transition: var(--transition);
            }

            .btn-payment {
                background-color: var(--primary);
                color: #fff;
            }

            .btn-payment:hover {
                background-color: #b5101f;
                color: #fff;
            }

            .btn-cancel {
                background-color: #dc3545;
                color: #fff;
            }

            .btn-cancel:hover {
                background-color: #c82333;
                color: #fff;
            }

            .timestamp {
                text-align: right;
                color: #7f8c8d;
                font-size: 0.9rem;
            }
        </style>
    </head>

    <body>
        <div class="container mt-5 mb-5">
            <div class="section-title">
                <h6>// Booking Details //</h6>
                <h1>View Your Booking</h1>
            </div>

            <% String message = request.getParameter("message");
                String messageType = request.getParameter("type");
                if (message != null && !message.isEmpty()) {%>
            <div class="alert alert-<%= messageType != null ? messageType : "info"%> alert-dismissible fade show" role="alert">
                <%= message%>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% }%>

            <div class="booking-details-card">
                <div class="row">
                    <div class="col-12 mb-3 d-flex justify-content-between align-items-center">
                        <h3 class="card-title">Booking Info</h3>
                        <a href="mybooking.jsp" class="text-decoration-none text-danger fw-semibold">← Back to Bookings</a>
                    </div>
                    <div class="col-md-6">
                        <p class="info-text"><strong>Booking ID:</strong> <%= booking.getBookingId()%></p>
                        <p class="info-text"><strong>Booking Date:</strong> <%= booking.getBookingDate()%></p>
                        <p class="info-text"><strong>Start Date:</strong> <%= booking.getBookingStartDate()%></p>
                        <p class="info-text"><strong>End Date:</strong> <%= booking.getBookingEndDate()%></p>
                        <p class="info-text"><strong>Status:</strong> 
                            <span class="status-badge status-<%= booking.getBookingStatus().replace(" ", "")%>">
                                <%= booking.getBookingStatus()%>
                            </span>
                        </p>
                    </div>
                    <div class="col-md-6">
                        <p class="info-text"><strong>Client ID:</strong> <%= booking.getClientId()%></p>
                        <p class="info-text"><strong>Duration:</strong>
                            <%
                                try {
                                    Date startDate = sdf.parse(booking.getBookingStartDate());
                                    Date endDate = sdf.parse(booking.getBookingEndDate());
                                    long diff = endDate.getTime() - startDate.getTime();
                                    long days = diff / (1000 * 60 * 60 * 24) + 1;
                                    out.print(days + (days == 1 ? " day" : " days"));
                                } catch (Exception ex) {
                                    out.print("N/A");
                                }
                            %>
                        </p>
                    </div>
                </div>
            </div>

            <div class="booking-details-card">
                <h3 class="card-title">Vehicle Information</h3>
                <div class="row">
                    <div class="col-md-4">
                        <img src="<%= vehicle != null && vehicle.getVehicleImagePath() != null ? vehicle.getVehicleImagePath() : "images/default.jpg"%>" class="vehicle-image" alt="Vehicle Image">
                    </div>
                    <div class="col-md-8">
                        <% if (vehicle != null) {%>
                        <p class="info-text"><strong>Brand:</strong> <%= vehicle.getVehicleBrand()%></p>
                        <p class="info-text"><strong>Model:</strong> <%= vehicle.getVehicleModel()%></p>
                        <p class="info-text"><strong>Type:</strong> <%= vehicle.getVehicleCategory()%></p>
                        <p class="info-text"><strong>Fuel:</strong> <%= vehicle.getVehicleFuelType()%></p>
                        <p class="info-text"><strong>Transmission:</strong> <%= vehicle.getTransmissionType()%></p>
                        <p class="info-text"><strong>Rate Per Day:</strong> RM <%= String.format("%.2f", Double.parseDouble(vehicle.getVehicleRatePerDay()))%></p>
                        <% } else { %>
                        <p class="text-muted fst-italic">No vehicle information available.</p>
                        <% } %>
                    </div>
                </div>
            </div>

            <div class="booking-details-card">
                <h3 class="card-title">Payment Information</h3>
                <% if (payment != null) {%>
                <p class="info-text"><strong>Payment ID:</strong> <%= payment.getPaymentID()%></p>
                <p class="info-text"><strong>Amount:</strong> RM <%= String.format("%.2f", payment.getAmount())%></p>
                <p class="info-text"><strong>Type:</strong> <%= payment.getPaymentType()%></p>
                <p class="info-text"><strong>Status:</strong> 
                    <span class="status-badge status-<%= payment.getPaymentStatus().replace(" ", "")%>">
                        <%= payment.getPaymentStatus()%>
                    </span>
                </p>
                <% } else { %>
                <p class="text-muted fst-italic">Payment not made yet.</p>
                <% } %>
            </div>

            <div class="text-center mb-4">
                <% if ("Pending".equalsIgnoreCase(booking.getBookingStatus()) && (payment == null || !"Completed".equalsIgnoreCase(payment.getPaymentStatus()))) {%>
                <a href="booking-payment.jsp?bookingId=<%= booking.getBookingId()%>" class="btn btn-payment btn-custom me-2">Proceed to Payment</a>
                <% } %>
                <% if ("Pending".equalsIgnoreCase(booking.getBookingStatus()) || "Confirmed".equalsIgnoreCase(booking.getBookingStatus())) {%>
                <a href="CancelBookingServlet?bookingId=<%= booking.getBookingId()%>&returnPage=booking-details.jsp" class="btn btn-cancel btn-custom">Cancel Booking</a>
                <% }%>
            </div>

            <div class="timestamp mb-5">Last updated: <%= currentDateTime%></div>
        </div>

        <jsp:include page="client-footer.jsp" />
    </body>
</html>
