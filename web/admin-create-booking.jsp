<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.model.Vehicle"%>
<%@ page import="com.vehiclerental.db.Client"%>
<%@ page import="com.vehiclerental.db.Admin"%>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.time.LocalDate"%>
<%@ page import="java.time.format.DateTimeFormatter"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.util.Date"%>
<%@ page import="java.util.logging.Logger"%>
<%@ page import="java.util.logging.Level"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Logger logger = Logger.getLogger("admin-create-booking.jsp");
    String errorMessage = null;
    String successMessage = null;
    AdminOperation adminOp = new AdminOperation();
    List<Vehicle> availableVehicles = new ArrayList<>();
    List<Client> clients = new ArrayList<>();
    String currentDate = LocalDate.now().format(DateTimeFormatter.ISO_LOCAL_DATE);

    // Retrieve admin object from session
    Admin admin = (Admin) session.getAttribute("admin");
    
    // Redirect to login if admin not logged in
    if (admin == null || admin.getAdminID() == null || admin.getAdminID().isEmpty()) {
        response.sendRedirect("index.jsp?message=Please+log+in+to+create+bookings.&type=warning");
        return;
    }

    String adminId = admin.getAdminID();
    logger.log(Level.INFO, "Admin ID: {0}", adminId);

    try {
        availableVehicles = adminOp.getVehicleList();
        clients = adminOp.getClientList();
    } catch (Exception e) {
        errorMessage = "An error occurred while loading data: " + e.getMessage();
        logger.log(Level.SEVERE, "Error loading data", e);
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Create Booking</title>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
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
                            <h2>Create New Booking</h2>
                            <a href="admin-bookings.jsp" class="btn btn-secondary">
                                <i class="fas fa-arrow-left"></i> Back to Bookings
                            </a>
                        </div>

                        <% if (errorMessage != null) { %>
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage%>
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        <% } %>

                        <% if (successMessage != null) { %>
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <i class="fas fa-check-circle me-2"></i><%= successMessage%>
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        <% } %>

                        <form class="card shadow-sm" id="createBookingForm" action="CreateBooking" method="POST">
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="card mb-4">
                                            <div class="card-header bg-light">
                                                <h5 class="card-title mb-0">Client Information</h5>
                                            </div>
                                            <div class="card-body">
                                                <div class="mb-3">
                                                    <label for="clientId" class="form-label">Select Client</label>
                                                    <select name="clientId" id="clientId" class="form-select" required onchange="validateForm()">
                                                        <option value="">Select a client</option>
                                                        <% for (Client client : clients) { %>
                                                            <option value="<%= client.getClientID() %>">
                                                                <%= client.getClientID() %> - <%= client.getName() %>
                                                            </option>
                                                        <% } %>
                                                    </select>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="card mb-4">
                                            <div class="card-header bg-light">
                                                <h5 class="card-title mb-0">Vehicle Information</h5>
                                            </div>
                                            <div class="card-body">
                                                <div class="mb-3">
                                                    <label for="vehicleId" class="form-label">Select Vehicle</label>
                                                    <select name="vehicleId" id="vehicleId" class="form-select" required onchange="checkVehicleAvailability(this.value)">
                                                        <option value="">Select a vehicle</option>
                                                        <% for (Vehicle vehicle : availableVehicles) { %>
                                                            <option value="<%= vehicle.getVehicleId() %>" data-rate="<%= vehicle.getVehicleRatePerDay() %>">
                                                                <%= vehicle.getVehicleId() %> - <%= vehicle.getVehicleBrand() %> <%= vehicle.getVehicleModel() %> 
                                                                (RM<%= vehicle.getVehicleRatePerDay() %>/day)
                                                            </option>
                                                        <% } %>
                                                    </select>
                                                    <div id="availabilityMessage" class="mt-2"></div>
                                                    <div id="unavailableDates" class="mt-3" style="display: none;">
                                                        <h6 class="mb-2">Unavailable Dates</h6>
                                                        <div id="unavailableDatesList" class="d-flex flex-wrap gap-2"></div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="card mb-4">
                                            <div class="card-header bg-light">
                                                <h5 class="card-title mb-0">Booking Details</h5>
                                            </div>
                                            <div class="card-body">
                                                <div class="mb-3">
                                                    <label for="startDate" class="form-label">Start Date</label>
                                                    <input type="text" name="startDate" id="startDate" class="form-control" required placeholder="Select start date" onchange="validateForm()">
                                                </div>
                                                <div class="mb-3">
                                                    <label for="endDate" class="form-label">End Date</label>
                                                    <input type="text" name="endDate" id="endDate" class="form-control" required placeholder="Select end date" onchange="validateForm()">
                                                </div>
                                                <div class="mb-3">
                                                    <label for="totalCost" class="form-label">Total Cost (RM)</label>
                                                    <input type="text" name="totalCost" id="totalCost" class="form-control" readonly required>
                                                </div>
                                                <div class="mb-3">
                                                    <label for="paymentType" class="form-label">Payment Method</label>
                                                    <select name="paymentType" id="paymentType" class="form-select" required onchange="validateForm()">
                                                        <option value="">Select payment method</option>
                                                        <option value="Cash">Cash</option>
                                                        <option value="Debit Card">Debit Card</option>
                                                        <option value="Credit Card">Credit Card</option>
                                                    </select>
                                                </div>
                                                <input type="hidden" name="assignedDate" value="<%= currentDate %>">
                                                <input type="hidden" name="bookingDate" value="<%= currentDate %>">
                                                <input type="hidden" name="adminId" value="<%= adminId %>">
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div class="d-flex justify-content-end gap-2 mt-4">
                                    <a href="admin-bookings.jsp" class="btn btn-secondary">
                                        <i class="fas fa-times"></i> Cancel
                                    </a>
                                    <button type="submit" class="btn btn-primary" id="submitBtn" disabled>
                                        <i class="fas fa-save"></i> Create Booking
                                    </button>
                                </div>
                            </div>
                        </form>

                        <div class="text-muted text-end mt-3">
                            <small>Last updated: <%= new SimpleDateFormat("yyyy-MM-dd hh:mm a z").format(new Date()) %></small>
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
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <script src="lib/wow/wow.min.js"></script>
        <script src="lib/easing/easing.min.js"></script>
        <script src="lib/waypoints/waypoints.min.js"></script>
        <script src="lib/counterup/counterup.min.js"></script>
        <script src="lib/owlcarousel/owl.carousel.min.js"></script>

        <!-- Dashboard JavaScript -->
        <script src="js/dashboard.js"></script>

        <script>
            let bookedDates = [];
            const startDateInput = document.getElementById('startDate');
            const endDateInput = document.getElementById('endDate');
            const availabilityMessage = document.getElementById('availabilityMessage');
            const unavailableDatesDiv = document.getElementById('unavailableDates');
            const unavailableDatesList = document.getElementById('unavailableDatesList');

            // Initialize Flatpickr for startDate and endDate
            const startPicker = flatpickr("#startDate", {
                dateFormat: "Y-m-d",
                minDate: "<%= currentDate %>",
                disable: bookedDates,
                onChange: function(selectedDates) {
                    if (selectedDates.length > 0) {
                        endPicker.set('minDate', selectedDates[0]);
                        validateDates();
                    }
                }
            });

            const endPicker = flatpickr("#endDate", {
                dateFormat: "Y-m-d",
                minDate: "<%= currentDate %>",
                disable: bookedDates,
                onChange: function() {
                    validateDates();
                }
            });

            function formatDate(dateStr) {
                return new Date(dateStr).toLocaleDateString('en-US', {
                    year: 'numeric',
                    month: 'short',
                    day: 'numeric'
                });
            }

            function showMessage(message, type) {
                availabilityMessage.innerHTML = `<div class="alert alert-${type} mb-0">${message}</div>`;
            }

            function displayUnavailableDates(dates) {
                if (!dates || dates.length === 0) {
                    unavailableDatesDiv.style.display = 'none';
                    startPicker.set('disable', []);
                    endPicker.set('disable', []);
                    return;
                }
                unavailableDatesDiv.style.display = 'block';
                unavailableDatesList.innerHTML = '';
                dates.sort().forEach(date => {
                    const dateItem = document.createElement('div');
                    dateItem.className = 'badge bg-secondary';
                    dateItem.textContent = formatDate(date);
                    unavailableDatesList.appendChild(dateItem);
                });
                startPicker.set('disable', dates);
                endPicker.set('disable', dates);
            }

            function checkVehicleAvailability(vehicleId) {
                if (!vehicleId) {
                    showMessage('Please select a vehicle', 'danger');
                    startPicker.set('disable', []);
                    endPicker.set('disable', []);
                    startPicker.setDate(null);
                    endPicker.setDate(null);
                    unavailableDatesDiv.style.display = 'none';
                    return;
                }
                showMessage('Checking availability...', 'info');
                fetch('get-vehicle-booked-dates.jsp?vehicleId=' + vehicleId)
                    .then(response => response.json())
                    .then(dates => {
                        bookedDates = dates;
                        displayUnavailableDates(dates);
                        if (dates.length > 0) {
                            showMessage(`This vehicle has ${dates.length} booked dates`, 'warning');
                            // Clear dates if previously selected, as booked dates have changed
                            startPicker.setDate(null);
                            endPicker.setDate(null);
                        } else {
                            showMessage('This vehicle is available for all dates', 'success');
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        showMessage('Error checking availability', 'danger');
                    });
            }

            function validateForm() {
                const clientId = document.getElementById('clientId').value;
                const vehicleId = document.getElementById('vehicleId').value;
                const startDate = startPicker.selectedDates[0];
                const endDate = endPicker.selectedDates[0];
                const paymentType = document.getElementById('paymentType').value;
                const submitBtn = document.getElementById('submitBtn');

                // Basic validation
                if (!clientId || !vehicleId || !startDate || !endDate || !paymentType) {
                    submitBtn.disabled = true;
                    return;
                }

                // Date validation
                const today = new Date();
                today.setHours(0, 0, 0, 0);

                if (startDate < today) {
                    showMessage('Start date cannot be in the past', 'danger');
                    submitBtn.disabled = true;
                    return;
                }

                if (endDate < startDate) {
                    showMessage('End date must be after start date', 'danger');
                    submitBtn.disabled = true;
                    return;
                }

                // Check for booked dates
                const selectedDates = [];
                let current = new Date(startDate);
                while (current <= endDate) {
                    selectedDates.push(current.toISOString().split('T')[0]);
                    current.setDate(current.getDate() + 1);
                }

                const hasBookedDates = selectedDates.some(date => bookedDates.includes(date));
                if (hasBookedDates) {
                    showMessage('Selected dates include unavailable dates', 'danger');
                    submitBtn.disabled = true;
                    return;
                }

                // If all validations pass
                showMessage('All validations passed. Ready to create booking.', 'success');
                submitBtn.disabled = false;
            }

            function validateDates() {
                const start = startPicker.selectedDates[0];
                const end = endPicker.selectedDates[0];
                const today = new Date();
                today.setHours(0, 0, 0, 0);

                // Skip validation if either date is not selected
                if (!start || !end) {
                    validateForm();
                    return;
                }

                if (start < today) {
                    showMessage('Start date cannot be in the past', 'danger');
                    startPicker.setDate(null);
                    validateForm();
                    return;
                }

                if (end < start) {
                    showMessage('End date must be after start date', 'danger');
                    endPicker.setDate(null);
                    validateForm();
                    return;
                }

                const selectedDates = [];
                let current = new Date(start);
                while (current <= end) {
                    selectedDates.push(current.toISOString().split('T')[0]);
                    current.setDate(current.getDate() + 1);
                }

                const hasBookedDates = selectedDates.some(date => bookedDates.includes(date));
                if (hasBookedDates) {
                    showMessage('Selected dates include unavailable dates', 'danger');
                    startPicker.setDate(null);
                    endPicker.setDate(null);
                } else {
                    showMessage('Selected dates are available', 'success');
                    // Calculate total cost
                    const vehicleSelect = document.getElementById('vehicleId');
                    const selectedOption = vehicleSelect.options[vehicleSelect.selectedIndex];
                    const ratePerDay = parseFloat(selectedOption.dataset.rate);
                    const days = Math.ceil((end - start) / (1000 * 60 * 60 * 24)) + 1;
                    const totalCost = ratePerDay * days;
                    document.getElementById('totalCost').value = totalCost.toFixed(2);
                }
                validateForm();
            }

            document.getElementById('createBookingForm').addEventListener('submit', function(e) {
                e.preventDefault();
                validateForm();
                
                if (!document.getElementById('submitBtn').disabled) {
                    this.submit();
                }
            });
        </script>
    </body>
</html>