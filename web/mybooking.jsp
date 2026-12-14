<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="com.vehiclerental.db.DBOperation" %>
<%@ page import="com.vehiclerental.model.Booking, com.vehiclerental.model.Vehicle" %>
<%@ page import="com.vehiclerental.db.User, com.vehiclerental.db.Client" %>
<%@ page import="java.util.logging.Logger, java.util.logging.Level" %>

<%
    Logger logger = Logger.getLogger("mybooking.jsp");
    logger.setLevel(Level.FINE);

    User user = (User) session.getAttribute("user");
    Client client = (Client) session.getAttribute("client");

    if (user == null || client == null || client.getClientID() == null || client.getClientID().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/index.jsp?message=Please+log+in+to+view+your+bookings.&type=warning");
        return;
    }

    String clientId = client.getClientID();
    DBOperation uiAccessObject = new DBOperation();
    List<Booking> allBookings = new ArrayList<>();

    try {
        allBookings = uiAccessObject.getAllBookingByClientID(clientId);
    } catch (Exception e) {
        logger.log(Level.SEVERE, "Error retrieving bookings", e);
    }

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat timeSdf = new SimpleDateFormat("hh:mm a z");
    String currentDateTime = sdf.format(new Date()) + " " + timeSdf.format(new Date());
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
        <title>TggEzCar - My Bookings</title>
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

            .filter-buttons {
                display: flex;
                justify-content: center;
                flex-wrap: wrap;
                gap: 0.5rem;
                margin: 2rem 0 1rem;
            }

            .filter-btn {
                padding: 0.5rem 1.5rem;
                border: 2px solid var(--primary);
                border-radius: var(--border-radius);
                background-color: white;
                color: var(--primary);
                font-weight: 500;
                transition: var(--transition);
                text-transform: uppercase;
            }

            .filter-btn:hover,
            .filter-btn.active {
                background-color: var(--primary);
                color: white;
            }

            .booking-item {
                display: flex;
                background: white;
                border-radius: var(--border-radius);
                overflow: hidden;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
                margin-bottom: 1.5rem;
                transition: var(--transition);
            }

            .booking-item:hover {
                transform: translateY(-4px);
                box-shadow: 0 8px 20px rgba(0, 0, 0, 0.1);
            }

            .booking-image-container img {
                width: 220px;
                height: 100%;
                object-fit: cover;
            }

            .booking-details {
                flex-grow: 1;
                padding: 1rem 1.5rem;
            }

            .booking-details p {
                margin: 0.3rem 0;
                font-size: 0.95rem;
                color: var(--secondary);
            }

            .booking-details strong {
                color: var(--dark);
            }

            .booking-info {
                background-color: var(--light);
                padding: 1rem;
                min-width: 160px;
                display: flex;
                flex-direction: column;
                justify-content: center;
                align-items: center;
                text-align: center;
            }

            .total-cost {
                color: #27ae60;
                font-size: 1.1rem;
                font-weight: bold;
            }

            .status {
                margin-top: 0.5rem;
                font-size: 0.8rem;
                padding: 0.3rem 0.8rem;
                border-radius: 12px;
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

            .no-bookings {
                text-align: center;
                color: #7f8c8d;
                padding: 2rem;
            }

            .timestamp {
                text-align: right;
                color: #7f8c8d;
                font-size: 0.9rem;
                margin-top: 1rem;
            }

            .hidden {
                display: none !important;
            }
        </style>
    </head>

    <body>
        <div class="container mt-5 mb-5">
            <% String message = request.getParameter("message");
                String messageType = request.getParameter("type");
                if (message != null && !message.isEmpty()) {%>
            <div class="alert alert-<%= messageType != null ? messageType : "info"%> alert-dismissible fade show" role="alert">
                <%= message%>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% } %>

            <div class="filter-buttons">
                <button class="filter-btn active" data-status="Pending">Pending</button>
                <button class="filter-btn" data-status="Confirmed">Confirmed</button>
                <button class="filter-btn" data-status="Completed">Completed</button>
                <button class="filter-btn" data-status="Cancelled">Cancelled</button>
                <button class="filter-btn" data-status="all">All</button>
            </div>

            <% if (allBookings == null || allBookings.isEmpty()) { %>
            <div class="no-bookings">No booking records found for this client.</div>
            <% } else { %>
            <div id="bookingCardsList">
                <% for (Booking booking : allBookings) {
                        try {
                            Vehicle vehicle = uiAccessObject.getVehicleById(Integer.parseInt(booking.getVehicleId()));
                            if (vehicle == null) {
                                continue;
                            }
                            String bookingStatus = booking.getBookingStatus() != null ? booking.getBookingStatus().trim() : "Unknown";
                            double cost = 0.0;
                            try {
                                cost = Double.parseDouble(booking.getTotalCost());
                            } catch (Exception ex) {
                                cost = 0.0;
                            }
                %>
                <div class="booking-item" data-status="<%= bookingStatus%>" onclick="window.location = 'booking-details.jsp?bookingId=<%= booking.getBookingId()%>'">
                    <div class="booking-image-container">
                        <img src="<%= vehicle.getVehicleImagePath() != null ? vehicle.getVehicleImagePath() : "images/default.jpg"%>" alt="Vehicle Image">
                    </div>
                    <div class="booking-details">
                        <p><strong>Booking ID:</strong> <%= booking.getBookingId()%></p>
                        <p><strong>Vehicle:</strong> <%= vehicle.getVehicleBrand() + " " + vehicle.getVehicleModel()%></p>
                        <p><strong>Start Date:</strong> <%= booking.getBookingStartDate()%></p>
                        <p><strong>End Date:</strong> <%= booking.getBookingEndDate()%></p>
                        <p><strong>Booking Date:</strong> <%= booking.getBookingDate()%></p>
                    </div>
                    <div class="booking-info">
                        <div class="total-cost">RM <%= String.format("%.2f", cost)%></div>
                        <div class="status status-<%= bookingStatus.replace(" ", "")%>"><%= bookingStatus%></div>
                    </div>
                </div>
                <% } catch (Exception e) {
                            continue;
                        }
                    } %>
            </div>
            <% }%>

            <div class="timestamp">Last updated: <%= currentDateTime%></div>
        </div>

        <jsp:include page="client-footer.jsp" />

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                const filterButtons = document.querySelectorAll('.filter-btn');
                const bookingCards = document.querySelectorAll('.booking-item');
                const listContainer = document.getElementById('bookingCardsList');
                const noBookings = document.querySelector('.no-bookings');

                function filterCards(status) {
                    let count = 0;
                    bookingCards.forEach(card => {
                        const cardStatus = card.getAttribute('data-status').trim();
                        if (status === 'all' || cardStatus === status) {
                            card.classList.remove('hidden');
                            count++;
                        } else {
                            card.classList.add('hidden');
                        }
                    });

                    if (count === 0) {
                        noBookings.style.display = 'block';
                        listContainer.style.display = 'none';
                    } else {
                        noBookings.style.display = 'none';
                        listContainer.style.display = 'block';
                    }
                }

                filterButtons.forEach(btn => {
                    btn.addEventListener('click', function () {
                        filterButtons.forEach(b => b.classList.remove('active'));
                        this.classList.add('active');
                        filterCards(this.dataset.status);
                    });
                });

                filterCards('Pending');
            });
        </script>
    </body>
</html>
