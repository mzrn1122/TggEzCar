<%-- 
    Document   : booking-payment.jsp
    Created on : 15 Jun 2025
    Author     : Naim Najmi
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="com.vehiclerental.db.DBOperation" %>
<%@ page import="com.vehiclerental.model.Booking, com.vehiclerental.model.Vehicle" %>
<%@ page import="com.vehiclerental.model.Payment, com.vehiclerental.db.Client, com.vehiclerental.db.User" %>
<%@ page import="java.util.logging.Logger, java.util.logging.Level" %>
<%@ page errorPage="error.jsp" %>

<%
    Logger logger = Logger.getLogger("booking-payment.jsp");
    User user = (User) session.getAttribute("user");
    Client client = (Client) session.getAttribute("client");

    if (user == null || client == null || client.getClientID() == null || client.getClientID().isEmpty()) {
        response.sendRedirect("index.jsp?message=Please+log+in+to+make+a+payment.&type=warning");
        return;
    }

    String bookingId = request.getParameter("bookingId");
    if (bookingId == null || bookingId.trim().isEmpty()) {
        response.sendRedirect("mybooking.jsp?message=Invalid+booking+ID.&type=danger");
        return;
    }

    DBOperation db = new DBOperation();
    Booking booking = null;
    Vehicle vehicle = null;
    Payment payment = null;

    try {
        booking = db.getBookingByBookingId(bookingId);
        if (booking == null || !booking.getClientId().equals(client.getClientID())) {
            response.sendRedirect("mybooking.jsp?message=Unauthorized+access+to+booking.&type=danger");
            return;
        }
        vehicle = booking.getVehicleId() != null ? db.getVehicleById(Integer.parseInt(booking.getVehicleId())) : null;
        payment = db.getPaymentById(bookingId);
    } catch (Exception e) {
        logger.log(Level.SEVERE, "Error fetching data", e);
    }

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat fmt = new SimpleDateFormat("hh:mm a z, EEEE");
    String currentDateTime = fmt.format(new Date()) + ", " + sdf.format(new Date());
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>TggEzCar - Booking Payment</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <jsp:include page="client-header.jsp" />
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
            }

            .section-title {
                text-align: center;
                margin-bottom: 2rem;
            }

            .section-title h6 {
                color: var(--primary);
                font-weight: 600;
                text-transform: uppercase;
                margin-bottom: 0.5rem;
            }

            .section-title h1 {
                font-size: 2.5rem;
                font-weight: 700;
                color: var(--dark);
            }

            .booking-container {
                background: white;
                border-radius: var(--border-radius);
                padding: 2.5rem;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
                transition: var(--transition);
                margin-bottom: 1.5rem;
            }

            .booking-container:hover {
                transform: translateY(-4px);
                box-shadow: 0 8px 20px rgba(0, 0, 0, 0.1);
            }

            .header-row {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 1.5rem;
                border-bottom: 2px solid var(--light);
                padding-bottom: 1rem;
            }

            .header-row h2 {
                font-size: 1.75rem;
                font-weight: 600;
                color: var(--dark);
            }

            .header-row a {
                color: var(--primary);
                text-decoration: none;
                font-weight: 500;
                transition: var(--transition);
            }

            .header-row a:hover {
                color: #b5101f;
            }

            .info-card {
                background: var(--light);
                border-radius: var(--border-radius);
                padding: 1.5rem;
                margin-bottom: 1.5rem;
                transition: var(--transition);
            }

            .info-card:hover {
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            }

            .info-card h4 {
                font-size: 1.25rem;
                font-weight: 600;
                color: var(--dark);
                margin-bottom: 1rem;
                border-bottom: 1px solid #e0e0e0;
                padding-bottom: 0.5rem;
            }

            .info-card p {
                margin: 0.3rem 0;
                font-size: 0.95rem;
                color: var(--secondary);
            }

            .info-card strong {
                color: var(--dark);
            }

            .vehicle-image {
                width: 100%;
                max-width: 220px;
                height: 140px;
                object-fit: cover;
                border-radius: var(--border-radius);
                margin-bottom: 1rem;
            }

            .status-badge {
                display: inline-block;
                padding: 0.3rem 0.8rem;
                border-radius: 12px;
                font-size: 0.8rem;
                font-weight: 600;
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

            .form-section label {
                font-weight: 600;
                color: var(--dark);
                margin-top: 1rem;
                display: block;
            }

            .form-section input,
            .form-section select {
                width: 100%;
                padding: 0.75rem;
                border-radius: var(--border-radius);
                border: 1px solid #d0d0d0;
                margin-top: 0.3rem;
                transition: var(--transition);
                font-size: 0.95rem;
            }

            .form-section input:focus,
            .form-section select:focus {
                border-color: var(--primary);
                box-shadow: 0 0 0 0.2rem rgba(216, 19, 36, 0.1);
                outline: none;
            }

            .form-section button {
                margin-top: 1.5rem;
                padding: 0.75rem 2rem;
                border: 2px solid var(--primary);
                border-radius: var(--border-radius);
                background-color: var(--primary);
                color: white;
                font-weight: 600;
                text-transform: uppercase;
                cursor: pointer;
                transition: var(--transition);
            }

            .form-section button:hover {
                background-color: transparent;
                color: var(--primary);
            }

            .bank-transfer-image {
                width: 100%;
                max-width: 300px;
                height: auto;
                border-radius: var(--border-radius);
                margin-top: 1rem;
            }

            #cardInfo,
            #bankTransferInfo {
                display: none;
            }

            .timestamp {
                text-align: right;
                color: #7f8c8d;
                font-size: 0.9rem;
                margin-top: 1.5rem;
            }

            .text-muted {
                color: #7f8c8d !important;
                font-style: italic;
            }
        </style>
    </head>
    <body>

        <div class="container-xxl py-5">
            <div class="container">
                <div class="section-title">
                    <h6>// Booking Payment //</h6>
                    <h1>Complete Your Payment</h1>
                </div>

                <% String message = request.getParameter("message");
                    String type = request.getParameter("type");
                    if (message != null && !message.isEmpty()) {%>
                <div class="alert alert-<%= type != null ? type : "info"%> alert-dismissible fade show" role="alert">
                    <%= message%>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
                <% }%>

                <div class="booking-container">
                    <div class="header-row">
                        <h2>Booking Payment</h2>
                        <a href="mybooking.jsp">← Back to My Bookings</a>
                    </div>

                    <div class="info-card">
                        <h4>Booking Information</h4>
                        <p><strong>Booking ID:</strong> <%= booking.getBookingId()%></p>
                        <p><strong>Start Date:</strong> <%= booking.getBookingStartDate()%></p>
                        <p><strong>End Date:</strong> <%= booking.getBookingEndDate()%></p>
                        <p><strong>Status:</strong> 
                            <span class="status-badge status-<%= booking.getBookingStatus().replace(" ", "")%>">
                                <%= booking.getBookingStatus()%>
                            </span>
                        </p>
                        <p><strong>Duration:</strong>
                            <%
                                try {
                                    Date start = sdf.parse(booking.getBookingStartDate());
                                    Date end = sdf.parse(booking.getBookingEndDate());
                                    long duration = (end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24) + 1;
                                    out.print(duration + " day" + (duration > 1 ? "s" : ""));
                                } catch (Exception e) {
                                    out.print("N/A");
                                }
                            %>
                        </p>
                    </div>

                    <div class="info-card">
                        <h4>Vehicle Information</h4>
                        <% if (vehicle != null) {%>
                        <img src="<%= vehicle.getVehicleImagePath() != null ? vehicle.getVehicleImagePath() : "images/default.jpg"%>" class="vehicle-image" alt="Vehicle Image">
                        <p><strong>Brand:</strong> <%= vehicle.getVehicleBrand()%></p>
                        <p><strong>Model:</strong> <%= vehicle.getVehicleModel()%></p>
                        <p><strong>Category:</strong> <%= vehicle.getVehicleCategory()%></p>
                        <p><strong>Fuel:</strong> <%= vehicle.getVehicleFuelType()%></p>
                        <p><strong>Transmission:</strong> <%= vehicle.getTransmissionType()%></p>
                        <p><strong>Rate/Day:</strong> RM <%= String.format("%.2f", Double.parseDouble(vehicle.getVehicleRatePerDay()))%></p>
                        <% } else { %>
                        <p class="text-muted fst-italic">No vehicle information available.</p>
                        <% } %>
                    </div>

                    <div class="info-card">
                        <h4>Payment Information</h4>
                        <% if (payment != null) {%>
                        <p><strong>Payment ID:</strong> <%= payment.getPaymentID()%></p>
                        <p><strong>Amount:</strong> RM <%= String.format("%.2f", payment.getAmount())%></p>
                        <p><strong>Payment Type:</strong> <%= payment.getPaymentType()%></p>
                        <p><strong>Status:</strong> 
                            <span class="status-badge status-<%= payment.getPaymentStatus().replace(" ", "")%>">
                                <%= payment.getPaymentStatus()%>
                            </span>
                        </p>
                        <% if (payment.getProofOfPayment() != null || "Confirmed".equalsIgnoreCase(payment.getPaymentStatus())) {%>
                        <p class="text-muted fst-italic">Payment proof already submitted. You can't submit again.</p>
                        <% if (payment.getProofOfPayment() != null) {%>
                        <p><strong>Proof:</strong> <a href="<%= payment.getProofOfPayment()%>" target="_blank">View</a></p>
                        <% } %>
                        <% } %>
                        <% } else {%>
                        <p><strong>Total:</strong> RM <%= booking.getTotalCost() != null ? String.format("%.2f", Double.parseDouble(booking.getTotalCost())) : "N/A"%></p>
                        <p class="text-muted fst-italic">No payment submitted yet.</p>
                        <% } %>
                    </div>

                    <% if ("Pending".equalsIgnoreCase(booking.getBookingStatus()) && (payment == null || !"Completed".equalsIgnoreCase(payment.getPaymentStatus()))) { %>
                    <div class="info-card form-section">
                        <h4>Submit Payment</h4>
                        <% if (payment != null && (payment.getProofOfPayment() != null || "Confirmed".equalsIgnoreCase(payment.getPaymentStatus()))) { %>
                        <p class="text-muted fst-italic">Payment proof already submitted. You can't submit again.</p>
                        <% } else {%>
                        <form action="SubmitPayment" method="post" enctype="multipart/form-data">
                            <input type="hidden" name="bookingId" value="<%= booking.getBookingId()%>">
                            <input type="hidden" name="paymentId" value="<%= payment != null ? payment.getPaymentID() : ""%>">

                            <label for="paymentType">Payment Type</label>
                            <select name="paymentType" id="paymentType" onchange="showPaymentDetails()" required>
                                <option value="">Select Payment Type</option>
                                <option value="Credit Card">Credit Card</option>
                                <option value="Debit Card">Debit Card</option>
                                <option value="Bank Transfer">Bank Transfer</option>
                                <option value="Cash">Cash</option>
                            </select>

                            <label for="amount">Amount (RM)</label>
                            <input type="number" name="amount" id="amount" value="<%= booking.getTotalCost() != null ? booking.getTotalCost() : "0.00"%>" step="0.01" readonly>

                            <div id="cardInfo">
                                <label for="cardNumber">Card Number</label>
                                <input type="text" name="cardNumber" id="cardNumber" placeholder="1234 5678 9012 3456" required>
                                <label for="cardName">Name on Card</label>
                                <input type="text" name="cardName" id="cardName" placeholder="John Doe" required>
                                <label for="expiryDate">Expiry Date</label>
                                <input type="text" name="expiryDate" id="expiryDate" placeholder="MM/YY" required>
                                <label for="cvv">CVV</label>
                                <input type="text" name="cvv" id="cvv" placeholder="123" required>
                            </div>

                            <div id="bankTransferInfo">
                                <p>Please transfer to this account:</p>
                                <img src="images/companyUsage/qr_carrentco.png" alt="Bank QR" class="bank-transfer-image">
                                <label for="proofOfPayment">Upload Proof (PDF/Image)</label>
                                <input type="file" name="proofOfPayment" id="proofOfPayment" accept="image/*,application/pdf">
                            </div>

                            <p class="text-muted fst-italic mt-2">Note: Cash payment is collected upon vehicle pickup.</p>

                            <button type="submit" id="submitButton">Submit Payment</button>
                        </form>
                        <% } %>
                    </div>
                    <% }%>

                    <div class="timestamp">Last updated: <%= currentDateTime%></div>
                </div>
            </div>
        </div>

        <jsp:include page="client-footer.jsp" />

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                const paymentType = document.getElementById("paymentType");
                const submitButton = document.getElementById("submitButton");
                const cardInfo = document.getElementById("cardInfo");
                const bankTransferInfo = document.getElementById("bankTransferInfo");
                const cardInputs = cardInfo.getElementsByTagName('input');
                const proofOfPayment = document.getElementById("proofOfPayment");
                const cardNumber = document.getElementById("cardNumber");
                const cardName = document.getElementById("cardName");
                const expiryDate = document.getElementById("expiryDate");
                const cvv = document.getElementById("cvv");

                // Initialize payment details on load
                showPaymentDetails();

                function showPaymentDetails() {
                    const type = paymentType.value;

                    // Toggle visibility of payment sections
                    cardInfo.style.display = (type === "Credit Card" || type === "Debit Card") ? "block" : "none";
                    bankTransferInfo.style.display = (type === "Bank Transfer") ? "block" : "none";

                    // Set required attributes
                    for (let i = 0; i < cardInputs.length; i++) {
                        cardInputs[i].required = (type === "Credit Card" || type === "Debit Card");
                    }
                    proofOfPayment.required = (type === "Bank Transfer");

                    // Update button state based on payment type and required fields
                    updateButtonState();
                }

                function updateButtonState() {
                    const type = paymentType.value;

                    if (type === "") {
                        submitButton.disabled = true;
                    } else if (type === "Cash") {
                        submitButton.disabled = false; // No additional fields required
                    } else if (type === "Credit Card" || type === "Debit Card") {
                        submitButton.disabled = !(cardNumber.value && cardName.value && expiryDate.value && cvv.value);
                    } else if (type === "Bank Transfer") {
                        submitButton.disabled = !(proofOfPayment.files.length > 0);
                    }
                }

                // Add event listeners for real-time updates
                paymentType.addEventListener("change", showPaymentDetails);
                cardNumber.addEventListener("input", updateButtonState);
                cardName.addEventListener("input", updateButtonState);
                expiryDate.addEventListener("input", updateButtonState);
                cvv.addEventListener("input", updateButtonState);
                proofOfPayment.addEventListener("change", updateButtonState);
            });
        </script>

    </body>
</html>