<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.time.LocalDate" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.DBOperation" %>
<%@ page import="java.util.ArrayList" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
        <title>TggEzCar - Booking Form</title>
        <!-- Flatpickr CSS and JS -->
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>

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
                font-family: 'Ubuntu', sans-serif;
                background-color: #f8f9fa;
                min-height: 100vh;
                margin: 0;
                padding: 0;
            }

            .booking-container {
                max-width: 1200px;
                margin: 2rem auto;
                padding: 2rem;
                background-color: #fff;
                border: 1px solid rgba(0,0,0,0.05);
                border-radius: var(--border-radius);
                box-shadow: 0 2px 10px rgba(0,0,0,0.05);
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 2rem;
                transition: var(--transition);
            }

            .booking-container:hover {
                box-shadow: 0 0 20px rgba(0,0,0,0.1);
            }

            .booking-vehicle-info, .form-group {
                padding: 1rem;
                background-color: var(--light);
                border-radius: var(--border-radius);
                box-shadow: 0 2px 5px rgba(0,0,0,0.05);
            }

            .booking-vehicle-info img {
                width: 100%;
                height: 300px;
                object-fit: cover;
                border-top-left-radius: var(--border-radius);
                border-top-right-radius: var(--border-radius);
                margin-bottom: 1rem;
            }

            .booking-vehicle-info h3 {
                font-family: 'Barlow', sans-serif;
                font-size: 1.5rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 0.75rem;
            }

            .booking-vehicle-info p {
                font-size: 1rem;
                margin-bottom: 0.75rem;
                color: var(--secondary);
                line-height: 1.5;
            }

            .form-group {
                margin-bottom: 1.5rem;
            }

            .form-group label {
                display: block;
                font-family: 'Barlow', sans-serif;
                font-size: 1.2rem;
                font-weight: 600;
                color: var(--secondary);
                margin-bottom: 0.5rem;
            }

            input.flatpickr-input {
                width: 100%;
                padding: 0.75rem 1rem;
                border: 1px solid #ced4da;
                border-radius: var(--border-radius);
                background-color: #fff;
                font-size: 1rem;
                font-family: 'Ubuntu', sans-serif;
                transition: var(--transition);
                box-sizing: border-box;
            }

            input.flatpickr-input:focus {
                border-color: var(--primary);
                box-shadow: 0 0 0 0.2rem rgba(216, 19, 36, 0.15);
                outline: none;
                background-color: #fff;
            }

            .duration-display {
                padding: 0.75rem 1rem;
                background-color: var(--light);
                border: 1px solid #ced4da;
                border-radius: var(--border-radius);
                box-shadow: 0 2px 5px rgba(0,0,0,0.05);
                font-family: 'Ubuntu', sans-serif;
                font-size: 1rem;
                color: var(--secondary);
                margin-top: 0.5rem;
                display: inline-block;
            }

            .total-cost-box {
                font-size: 1.5rem;
                font-weight: bold;
                color: var(--secondary);
                background-color: #f0f8ff;
                border: 2px solid var(--primary);
                padding: 1rem;
                margin: 1.5rem 0;
                border-radius: var(--border-radius);
                text-align: center;
                font-family: 'Barlow', sans-serif;
            }

            .book-btn {
                width: 100%;
                padding: 0.75rem;
                background-color: var(--primary);
                color: #fff;
                border: none;
                border-radius: var(--border-radius);
                font-weight: 600;
                font-family: 'Barlow', sans-serif;
                text-transform: uppercase;
                transition: var(--transition);
                cursor: pointer;
            }

            .book-btn:hover {
                background-color: #b30f1d;
                transform: translateY(-2px);
            }

            .error-message {
                color: #dc3545;
                text-align: center;
                padding: 1rem;
                background-color: rgba(220, 53, 69, 0.1);
                border-radius: var(--border-radius);
                margin: 1rem 0;
            }

            @media (max-width: 768px) {
                .booking-container {
                    grid-template-columns: 1fr;
                    padding: 1rem;
                }

                .booking-vehicle-info img {
                    height: 200px;
                }

                .booking-vehicle-info h3, .form-group label {
                    font-size: 1.3rem;
                }

                .booking-vehicle-info p, input.flatpickr-input, .duration-display {
                    font-size: 0.9rem;
                }

                .book-btn {
                    font-size: 0.9rem;
                    padding: 0.6rem;
                }
            }
        </style>
    </head>
    <body>
        <%
            Connection conn = null;
            PreparedStatement stmt = null;
            ResultSet rs = null;
            String errorMessage = null;
            List<LocalDate> vehicleBookedDates = new ArrayList<>();

            DBOperation dbOp = new DBOperation();
            vehicleBookedDates = dbOp.getBookedDatesForVehicle(Integer.parseInt(request.getParameter("vehicleID")));

            try {
                conn = DBConnection.getConnection();
                String vehicleID = request.getParameter("vehicleID");
                if (vehicleID != null && vehicleID.matches("\\d+")) {
                    stmt = conn.prepareStatement("SELECT * FROM vehicles WHERE vehicleID = ?");
                    stmt.setInt(1, Integer.parseInt(vehicleID));
                    rs = stmt.executeQuery();

                    if (rs.next()) {
                        String todayDateFormatted = LocalDate.now().toString(); // Current date: 2025-06-16
                        double dailyRate = rs.getDouble("ratePerDay");
                        String createdBy = ((Client) session.getAttribute("client")).getClientID();
        %>
        <div class="booking-container">
            <div class="booking-vehicle-info">
                <img src="<%= rs.getString("vehicleImagePath")%>" alt="Vehicle Image">
                <h3><%= rs.getString("brand")%> <%= rs.getString("model")%></h3>
                <p>Category: <%= rs.getString("category")%></p>
                <p>Rate per Day: RM <%= String.format("%.2f", dailyRate)%></p>
                <p>Registration No: <%= rs.getString("registrationNo")%></p>
            </div>

            <div>
                <form id="bookingForm" action="client-confirm-booking.jsp" method="post">
                    <input type="hidden" id="dailyRate" name="dailyRate" value="<%= dailyRate%>">
                    <input type="hidden" name="clientID" value="<%= createdBy%>">
                    <input type="hidden" name="vehicleId" value="<%= vehicleID%>">
                    <input type="hidden" name="assignedDate" value="<%= todayDateFormatted%>">
                    <input type="hidden" name="bookingDate" value="<%= todayDateFormatted%>">
                    <input type="hidden" id="totalCost" name="totalCost" value="0.00">

                    <div class="form-group">
                        <label for="startDate">Pickup Date:</label>
                        <input type="text" id="startDate" name="startDate" class="flatpickr-input" placeholder="Select Date" required>
                    </div>

                    <div class="form-group">
                        <label for="endDate">Return Date:</label>
                        <input type="text" id="endDate" name="endDate" class="flatpickr-input" placeholder="Select Date" required>
                    </div>

                    <div class="form-group">
                        <label for="duration">Duration (days):</label>
                        <span id="durationDisplay" class="duration-display">0</span>
                    </div>

                    <div id="totalCostBox" class="total-cost-box">
                        Estimated Cost: <span id="totalCostText">RM 0.00</span>
                    </div>

                    <button type="submit" class="book-btn">Proceed to Confirmation</button>
                </form>
            </div>
        </div>
        <%
                    } else {
                        errorMessage = "Vehicle not found.";
                    }
                } else {
                    errorMessage = "Invalid vehicle ID.";
                }
            } catch (Exception e) {
                errorMessage = "Error: " + e.getMessage();
            } finally {
                if (rs != null) {
                    rs.close();
                }
                if (stmt != null) {
                    stmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            }
            if (errorMessage != null) {
        %>
        <div class="error-message"><%= errorMessage%></div>
        <% }%>

        <jsp:include page="client-footer.jsp" />

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                // Get references to the form elements
                const startDateInput = document.getElementById('startDate');
                const endDateInput = document.getElementById('endDate');
                const durationDisplay = document.getElementById('durationDisplay');
                const dailyRateInput = document.getElementById('dailyRate');
                const totalCostHiddenInput = document.getElementById('totalCost');
                const totalCostTextSpan = document.getElementById('totalCostText');
                const bookingForm = document.getElementById('bookingForm');

                // Get the daily rate from the hidden input
                const dailyRate = parseFloat(dailyRateInput.value);

                // Convert vehicleBookedDates to an array of dates for Flatpickr
                const bookedDates = [
            <%
                    boolean first = true;
                    for (LocalDate date : vehicleBookedDates) {
                        if (!first) {
                            out.print(", ");
                        }
                        out.print("\"" + date.toString() + "\"");
                        first = false;
                    }
            %>
                ];

                // Initialize Flatpickr for start date
                flatpickr('#startDate', {
                    minDate: "<%= LocalDate.now().toString()%>", // Current date: 2025-06-16
                    disable: bookedDates,
                    dateFormat: "Y-m-d",
                    onChange: function (selectedDates, dateStr, instance) {
                        if (selectedDates.length > 0) {
                            endDateInput._flatpickr.set('minDate', dateStr);
                            calculateBookingDetails();
                        }
                    }
                });

                // Initialize Flatpickr for end date
                flatpickr('#endDate', {
                    minDate: "<%= LocalDate.now().toString()%>", // Current date: 2025-06-16
                    disable: bookedDates,
                    dateFormat: "Y-m-d",
                    onChange: calculateBookingDetails
                });

                /**
                 * Calculates the duration between two dates and updates the total cost.
                 */
                function calculateBookingDetails(selectedDates, dateStr, instance) {
                    const startDateValue = startDateInput.value;
                    const endDateValue = endDateInput.value;

                    if (!startDateValue || !endDateValue) {
                        durationDisplay.textContent = '0';
                        totalCostHiddenInput.value = '0.00';
                        totalCostTextSpan.textContent = 'RM 0.00';
                        return;
                    }

                    const startDate = new Date(startDateValue);
                    const endDate = new Date(endDateValue);

                    if (endDate < startDate) {
                        endDateInput.value = startDateValue;
                        console.warn("Return Date cannot be before Pickup Date. Resetting Return Date.");
                        calculateBookingDetails();
                        return;
                    }

                    const timeDifference = endDate.getTime() - startDate.getTime();
                    let durationDays = timeDifference === 0 ? 1 : Math.round(timeDifference / (1000 * 60 * 60 * 24)) + 1;
                    durationDays = Math.max(1, durationDays);

                    durationDisplay.textContent = durationDays;
                    const totalCost = dailyRate * durationDays;
                    totalCostHiddenInput.value = totalCost.toFixed(2);
                    totalCostTextSpan.textContent = `RM ${totalCost.toFixed(2)}`;
                }

                // Prevent form submission if dates are invalid
                bookingForm.addEventListener('submit', function (event) {
                    if (!startDateInput.value || !endDateInput.value) {
                        event.preventDefault();
                        alert('Please select both Pickup Date and Return Date.');
                        return;
                    }

                    const startDate = new Date(startDateInput.value);
                    const endDate = new Date(endDateInput.value);

                    if (endDate < startDate) {
                        event.preventDefault();
                        alert('Return Date cannot be before Pickup Date.');
                    }
                });
            });
        </script>
    </body>
</html>