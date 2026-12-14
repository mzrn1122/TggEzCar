<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.sql.*, java.time.LocalDate, java.time.temporal.ChronoUnit" %>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.model.Vehicle" %>
<%@ page import="com.vehiclerental.model.Booking" %>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.util.Date"%>
<%@ page import="java.text.DecimalFormat"%>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
        <title>TggEzCar - Booking Confirmation</title>

        <style>
            :root {
                --primary: #D81324;
                --secondary: #0B2154;
                --light: #F2F2F2;
                --dark: #111111;
                --border-radius: 8px;
                --box-shadow: 0 2px 10px rgba(0,0,0,0.05);
                --transition: all 0.3s ease;
            }

            body {
                font-family: 'Ubuntu', sans-serif;
                background-color: #f8f9fa;
                min-height: 100vh;
                margin: 0;
                padding: 0;
            }

            .booking-confirmation-container {
                max-width: 800px;
                margin: 2rem auto;
                padding: 2rem;
                background-color: #fff;
                border: 1px solid rgba(0,0,0,0.05);
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
                transition: var(--transition);
            }

            .booking-confirmation-container:hover {
                box-shadow: 0 0 20px rgba(0,0,0,0.1);
            }

            .booking-confirmation-container h2 {
                font-family: 'Barlow', sans-serif;
                font-size: 2rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 1rem;
                text-align: center;
            }

            .booking-confirmation-container > p {
                font-size: 1.1rem;
                color: var(--secondary);
                text-align: center;
                margin-bottom: 2rem;
            }

            .vehicle-info {
                display: flex;
                gap: 1.5rem;
                margin-bottom: 2rem;
                padding: 1.5rem;
                background-color: var(--light);
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
            }

            .vehicle-info img {
                width: 200px;
                height: 150px;
                object-fit: cover;
                border-radius: var(--border-radius);
                transition: var(--transition);
            }

            .vehicle-info img:hover {
                transform: scale(1.05);
            }

            .vehicle-details {
                flex: 1;
            }

            .vehicle-details h3 {
                font-family: 'Barlow', sans-serif;
                font-size: 1.8rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 0.8rem;
            }

            .vehicle-details p {
                font-size: 1.1rem;
                color: var(--secondary);
                margin-bottom: 0.5rem;
            }

            .details-section {
                margin-bottom: 2rem;
                padding: 1.5rem;
                background-color: var(--light);
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
            }

            .details-section h4 {
                font-family: 'Barlow', sans-serif;
                font-size: 1.5rem;
                font-weight: 600;
                color: var(--dark);
                margin-bottom: 1rem;
                border-bottom: 2px solid var(--light);
                padding-bottom: 0.5rem;
            }

            .details-section p {
                font-size: 1.1rem;
                color: var(--secondary);
                margin-bottom: 0.8rem;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }

            .details-section p strong {
                color: var(--dark);
                min-width: 150px;
                font-weight: 600;
                font-family: 'Barlow', sans-serif;
            }

            .duration {
                font-weight: 600;
                color: var(--dark);
            }

            .confirmation-actions {
                display: flex;
                gap: 1rem;
                justify-content: center;
                margin-top: 2rem;
            }

            .confirm-btn, .cancel-btn {
                display: inline-block;
                padding: 1rem 2rem;
                text-align: center;
                text-decoration: none;
                border-radius: var(--border-radius);
                font-weight: 600;
                font-family: 'Barlow', sans-serif;
                text-transform: uppercase;
                transition: var(--transition);
                cursor: pointer;
                border: none;
            }

            .confirm-btn {
                background-color: var(--primary);
                color: white;
            }

            .confirm-btn:hover {
                background-color: #b30f1d;
                transform: translateY(-2px);
                box-shadow: 0 4px 6px rgba(216, 19, 36, 0.2);
            }

            .cancel-btn {
                background-color: var(--secondary);
                color: white;
            }

            .cancel-btn:hover {
                background-color: #081a3f;
                transform: translateY(-2px);
                box-shadow: 0 4px 6px rgba(11, 33, 84, 0.2);
            }

            .error-message {
                color: #dc3545;
                text-align: center;
                padding: 1rem;
                margin: 1rem 0;
                background-color: rgba(220, 53, 69, 0.1);
                border: 1px solid rgba(220, 53, 69, 0.2);
                border-radius: var(--border-radius);
                font-family: 'Barlow', sans-serif;
            }

            @media (max-width: 768px) {
                .booking-confirmation-container {
                    margin: 1rem;
                    padding: 1rem;
                }

                .vehicle-info {
                    flex-direction: column;
                    align-items: center;
                    text-align: center;
                }

                .vehicle-info img {
                    width: 100%;
                    height: 200px;
                }

                .vehicle-details h3 {
                    font-size: 1.5rem;
                }

                .details-section h4 {
                    font-size: 1.3rem;
                }

                .details-section p {
                    font-size: 1rem;
                }

                .confirmation-actions {
                    flex-direction: column;
                }

                .confirm-btn, .cancel-btn {
                    width: 100%;
                }
            }
        </style>
    </head>
    <body>
        <%
            Logger logger = Logger.getLogger("client-confirm-booking.jsp");
            logger.setLevel(Level.INFO);
            logger.info("Starting booking confirmation process");

            String errorMessage = null;
            AdminOperation ao = new AdminOperation();

            // Retrieve form data from booking.jsp
            String vehicleId = request.getParameter("vehicleId");
            String clientId = request.getParameter("clientID");
            String assignedDate = request.getParameter("assignedDate");
            String bookingDate = request.getParameter("bookingDate");
            String startDate = request.getParameter("startDate");
            String endDate = request.getParameter("endDate");
            String totalCost = request.getParameter("totalCost");
            String createdBy = request.getParameter("createdBy");
            String bookingStatus = "Pending";

            // Validate required parameters
            if (vehicleId == null || clientId == null || startDate == null || endDate == null || totalCost == null) {
                errorMessage = "Missing required booking information.";
            } else {
                try {
                    // Fetch vehicle and client data
                    Vehicle vehicle = ao.getVehicleById(Integer.parseInt(vehicleId));
                    Client client = ao.getClientDataByClientID(clientId);

                    if (vehicle == null) {
                        errorMessage = "Vehicle not found.";
                    } else if (client == null) {
                        errorMessage = "Client not found.";
                    } else {
                        // Convert dates to calculate duration
                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                        Date start = sdf.parse(startDate);
                        Date end = sdf.parse(endDate);
                        long diffTime = Math.abs(end.getTime() - start.getTime());
                        long diffDays = diffTime / (1000 * 60 * 60 * 24); // Integer division, cast to long
                        int duration = (diffTime == 0) ? 1 : (int) (diffDays + 1); // 1 day if same date, otherwise add 1 for inclusive range

                        // Convert vehicle rate from String to double
                        String ratePerDayStr = vehicle.getVehicleRatePerDay();
                        double ratePerDay;
                        try {
                            ratePerDay = Double.parseDouble(ratePerDayStr);
                        } catch (NumberFormatException e) {
                            throw new Exception("Invalid vehicle rate format: " + ratePerDayStr);
                        }
                        double calculatedTotal = duration * ratePerDay;
                        double submittedTotal = Double.parseDouble(totalCost);

                        if (Math.abs(calculatedTotal - submittedTotal) > 0.01) {
                            errorMessage = "Total cost mismatch. Please try again.";
                        } else {
                            // Create Booking object
                            Booking booking = new Booking(clientId, vehicleId, assignedDate, bookingDate, startDate, endDate, totalCost, bookingStatus, createdBy);
                            logger.info("Created new Booking object: " + booking);

                            String vehicleImagePath = vehicle.getVehicleImagePath();
                            SimpleDateFormat timeSdf = new SimpleDateFormat("hh:mm a z");
                            String currentDateTime = sdf.format(new Date()) + " " + timeSdf.format(new Date());
        %>

        <div class="booking-confirmation-container">
            <h2>Booking Confirmation</h2>
            <p>Please review your booking and client details below before confirming.</p>

            <div class="vehicle-info">
                <img src="<%= vehicleImagePath%>" alt="<%= vehicle.getVehicleBrand()%> <%= vehicle.getVehicleModel()%>">
                <div class="vehicle-details">
                    <h3><%= vehicle.getVehicleBrand()%> <%= vehicle.getVehicleModel()%></h3>
                    <p><strong>Rate:</strong> RM<%= ratePerDay%>/day</p>
                </div>
            </div>

            <div class="details-section">
                <h4>Client Details</h4>
                <p><strong>Name:</strong> <%= client.getName()%></p>
                <p><strong>Client ID:</strong> <%= client.getClientID()%></p>
                <p><strong>Email:</strong> <%= client.getEmail()%></p>
                <p><strong>Phone:</strong> <%= client.getPhoneNumber()%></p>
            </div>

            <div class="details-section">
                <h4>Booking Details</h4>
                <p><strong>Start Date:</strong> <%= booking.getBookingStartDate()%></p>
                <p><strong>End Date:</strong> <%= booking.getBookingEndDate()%></p>
                <p><strong>Assigned Date:</strong> <%= booking.getAssignedDate()%></p>
                <p><strong>Total Cost:</strong> RM<%= booking.getTotalCost()%></p>
                <p><strong>Confirmation Date:</strong> <%= currentDateTime%></p>
                <p><strong>Duration:</strong> <span id="bookingDuration" class="duration"></span></p>
            </div>

            <div class="confirmation-actions">
                <form action="VehicleBooking" method="post">
                    <input type="hidden" name="vehicleId" value="<%= booking.getVehicleId()%>">
                    <input type="hidden" name="clientId" value="<%= booking.getClientId()%>">
                    <input type="hidden" name="assignedDate" value="<%= booking.getAssignedDate()%>">
                    <input type="hidden" name="bookingDate" value="<%= booking.getBookingDate()%>">
                    <input type="hidden" name="startDate" value="<%= booking.getBookingStartDate()%>">
                    <input type="hidden" name="endDate" value="<%= booking.getBookingEndDate()%>">
                    <input type="hidden" name="totalCost" value="<%= booking.getTotalCost()%>">
                    <input type="hidden" name="bookingStatus" value="<%= booking.getBookingStatus()%>">
                    <input type="hidden" name="createdBy" value="<%= booking.getCreatedBy()%>">
                    <button type="submit" class="confirm-btn">Confirm Booking</button>
                </form>
                <a href="booking.jsp?vehicleID=<%= vehicleId != null ? vehicleId : ""%>" class="cancel-btn">Cancel</a>
            </div>
        </div>
        <%
                        }
                    }
                } catch (Exception e) {
                    errorMessage = "Error processing booking: " + e.getMessage();
                }
            }

            if (errorMessage != null) {
        %>
        <div class="booking-confirmation-container">
            <div class="error-message">
                <i class="fas fa-exclamation-circle"></i> <%= errorMessage%>
                <p><a href="booking.jsp?vehicleID=<%= vehicleId != null ? vehicleId : ""%>" class="cancel-btn">Return to Booking</a></p>
            </div>
        </div>
        <%
            }
        %>

        <jsp:include page="client-footer.jsp" />

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                // Get start and end dates from hidden inputs
                const startDate = document.querySelector('input[name="startDate"]').value;
                const endDate = document.querySelector('input[name="endDate"]').value;
                const durationElement = document.getElementById('bookingDuration');

                if (startDate && endDate) {
                    // Calculate duration
                    const start = new Date(startDate);
                    const end = new Date(endDate);
                    const diffTime = Math.abs(end - start);
                    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24)); // Number of full days between
                    const duration = (diffTime === 0) ? 1 : diffDays + 1; // 1 day if same date, otherwise add 1 for inclusive range

                    // Display duration
                    durationElement.textContent = duration + (duration === 1 ? ' day' : ' days');
                } else {
                    durationElement.textContent = 'N/A';
                }
            });
        </script>
    </body>
</html>