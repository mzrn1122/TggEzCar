<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Reports</title>
        <!-- Add Font Awesome CSS -->
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" integrity="sha512-DTOQO9RWCH3ppGqcWaEA1BIZOC6xxalwEsw9c2QQeAIftl+Vegovlnee1c9QX4TctnWMn13TZye+giMm8e2LwA==" crossorigin="anonymous" referrerpolicy="no-referrer" />
        <!-- Add jQuery UI CSS -->
        <link rel="stylesheet" href="https://code.jquery.com/ui/1.13.2/themes/base/jquery-ui.css">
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
                        <!-- Page Header -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <h2>Reports</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="index.html">Home</a></li>
                                        <li class="breadcrumb-item active">Reports</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Message Section -->
                        <%
                            String message = (String) request.getAttribute("message");
                            String messageClass = (String) request.getAttribute("messageClass");
                            if (message != null && !message.isEmpty()) {
                        %>
                        <div class="alert <%= messageClass != null ? messageClass : "alert-info"%> alert-dismissible fade show" role="alert">
                            <%= message%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <%
                            }
                        %>

                        <!-- Report Generation Card -->
                        <div class="card">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fa-solid fa-chart-bar me-2"></i>Report Generation</h5>
                            </div>
                            <div class="card-body">
                                <!-- Tabs Navigation -->
                                <ul class="nav nav-tabs" id="reportTabs" role="tablist">
                                    <li class="nav-item" role="presentation">
                                        <button class="nav-link active" id="booking-tab" data-bs-toggle="tab" data-bs-target="#booking" type="button" role="tab" aria-controls="booking" aria-selected="true">Booking Reports</button>
                                    </li>
                                    <li class="nav-item" role="presentation">
                                        <button class="nav-link" id="vehicle-tab" data-bs-toggle="tab" data-bs-target="#vehicle" type="button" role="tab" aria-controls="vehicle" aria-selected="false">Vehicle Reports</button>
                                    </li>
                                    <li class="nav-item" role="presentation">
                                        <button class="nav-link" id="payment-tab" data-bs-toggle="tab" data-bs-target="#payment" type="button" role="tab" aria-controls="payment" aria-selected="false">Payment Reports</button>
                                    </li>
                                    <li class="nav-item" role="presentation">
                                        <button class="nav-link" id="maintenance-tab" data-bs-toggle="tab" data-bs-target="#maintenance" type="button" role="tab" aria-controls="maintenance" aria-selected="false">Maintenance Reports</button>
                                    </li>
                                    <li class="nav-item" role="presentation">
                                        <button class="nav-link" id="user-tab" data-bs-toggle="tab" data-bs-target="#user" type="button" role="tab" aria-controls="user" aria-selected="false">User Reports</button>
                                    </li>
                                </ul>

                                <!-- Tab Content -->
                                <div class="tab-content mt-4" id="reportTabsContent">
                                    <%-- Booking Reports Tab --%>
                                    <div class="tab-pane fade show active" id="booking" role="tabpanel" aria-labelledby="booking-tab">
                                        <div class="report-form p-4">
                                            <div class="d-flex justify-content-between align-items-center mb-4">
                                                <h5 class="mb-0"><i class="fa-solid fa-file-alt me-2"></i>Booking Reports</h5>
                                            </div>
                                            <form action="<%= request.getContextPath()%>/GenerateReport" method="post" target="_blank" id="bookingReportForm">
                                                <input type="hidden" name="reportCategory" value="booking">

                                                <div class="row g-4">
                                                    <!-- Report Type Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-chart-pie me-2"></i>Report Type</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="form-group">
                                                                    <select class="form-select" id="bookingReportType" name="reportType" required>
                                                                        <option value="">Select a report type</option>
                                                                        <option value="booking_summary">Booking Summary</option>
                                                                        <option value="detailed_bookings">Detailed Bookings</option>
                                                                        <option value="bookings_by_client">Bookings by Client</option>
                                                                    </select>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Duration Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-days me-2"></i>Duration</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="date-selection-group">
                                                                    <div class="row g-2">
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="bookingToday" name="dateRangeType" value="today" required>
                                                                                <label class="form-check-label" for="bookingToday">Today</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="bookingYesterday" name="dateRangeType" value="yesterday">
                                                                                <label class="form-check-label" for="bookingYesterday">Yesterday</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="bookingLast7Days" name="dateRangeType" value="last_7_days">
                                                                                <label class="form-check-label" for="bookingLast7Days">Last 7 Days</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="bookingThisMonth" name="dateRangeType" value="this_month">
                                                                                <label class="form-check-label" for="bookingThisMonth">This Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="bookingLastMonth" name="dateRangeType" value="last_month">
                                                                                <label class="form-check-label" for="bookingLastMonth">Last Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="bookingCustom" name="dateRangeType" value="custom">
                                                                                <label class="form-check-label" for="bookingCustom">Custom</label>
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Custom Date Range Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-week me-2"></i>Custom Date Range</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <label for="bookingStartDate" class="form-label">Start Date</label>
                                                                        <input type="text" class="form-control datepicker" id="bookingStartDate" name="startDate" placeholder="Select start date" disabled>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <label for="bookingEndDate" class="form-label">End Date</label>
                                                                        <input type="text" class="form-control datepicker" id="bookingEndDate" name="endDate" placeholder="Select end date" disabled>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Filters Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-filter me-2"></i>Optional Filters</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="bookingStatusFilter" class="form-label">Booking Status</label>
                                                                            <select class="form-select" id="bookingStatusFilter" name="bookingStatus">
                                                                                <option value="">All</option>
                                                                                <option value="Pending">Pending</option>
                                                                                <option value="Confirmed">Confirmed</option>
                                                                                <option value="Completed">Completed</option>
                                                                                <option value="Cancelled">Cancelled</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="vehicleFilter" class="form-label">Vehicle</label>
                                                                            <select class="form-select" id="vehicleFilter" name="vehicleId">
                                                                                <option value="">All Vehicles</option>
                                                                                <option value="1">Vehicle Model 1</option>
                                                                                <option value="2">Vehicle Model 2</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Submit Button -->
                                                    <div class="col-12 text-end">
                                                        <button type="submit" class="btn btn-primary">
                                                            <i class="fa-solid fa-file-export me-2"></i>Generate Report
                                                        </button>
                                                    </div>
                                                </div>
                                            </form>
                                            <script>
                                                // Booking tab: Enable/disable custom date fields and form validation
                                                document.querySelectorAll('#booking input[name="dateRangeType"]').forEach(function (radio) {
                                                    radio.addEventListener('change', function () {
                                                        const startDateInput = document.getElementById('bookingStartDate');
                                                        const endDateInput = document.getElementById('bookingEndDate');
                                                        const isCustom = this.value === 'custom';
                                                        startDateInput.disabled = !isCustom;
                                                        endDateInput.disabled = !isCustom;
                                                        if (isCustom) {
                                                            startDateInput.required = true;
                                                            endDateInput.required = true;
                                                        } else {
                                                            startDateInput.required = false;
                                                            endDateInput.required = false;
                                                            startDateInput.value = '';
                                                            endDateInput.value = '';
                                                        }
                                                    });
                                                });

                                                document.getElementById('bookingReportForm').addEventListener('submit', function (e) {
                                                    const reportType = document.getElementById('bookingReportType').value;
                                                    const dateRangeType = document.querySelector('input[name="dateRangeType"]:checked');
                                                    const startDate = document.getElementById('bookingStartDate');
                                                    const endDate = document.getElementById('bookingEndDate');

                                                    if (!reportType) {
                                                        e.preventDefault();
                                                        alert('Please select a report type.');
                                                        return;
                                                    }

                                                    if (!dateRangeType) {
                                                        e.preventDefault();
                                                        alert('Please select a date range.');
                                                        return;
                                                    }

                                                    if (dateRangeType.value === 'custom' && (!startDate.value || !endDate.value)) {
                                                        e.preventDefault();
                                                        alert('Please select both start and end dates for custom range.');
                                                        return;
                                                    }
                                                });
                                            </script>
                                        </div>
                                    </div>

                                    <%-- Vehicle Reports Tab --%>
                                    <div class="tab-pane fade" id="vehicle" role="tabpanel" aria-labelledby="vehicle-tab">
                                        <div class="report-form p-4">
                                            <div class="d-flex justify-content-between align-items-center mb-4">
                                                <h5 class="mb-0"><i class="fa-solid fa-car me-2"></i>Vehicle Reports</h5>
                                            </div>
                                            <form action="<%= request.getContextPath()%>/GenerateReport" method="post" target="_blank" id="vehicleReportForm">
                                                <input type="hidden" name="reportCategory" value="vehicle">

                                                <div class="row g-4">
                                                    <!-- Report Type Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-list me-2"></i>Report Type</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="form-group">
                                                                    <select class="form-select" id="vehicleReportType" name="reportType" required>
                                                                        <option value="">Select a report type</option>
                                                                        <option value="vehicle_list">Vehicle List</option>
                                                                        <option value="availability_summary">Availability Summary</option>
                                                                        <option value="usage_summary">Usage Summary</option>
                                                                        <option value="mileage_report">Mileage Report</option>
                                                                        <option value="rental_performance">Rental Performance</option>
                                                                    </select>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Duration Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-days me-2"></i>Duration</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="date-selection-group">
                                                                    <div class="row g-2">
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="vehicleThisMonth" name="dateRangeType" value="this_month" required>
                                                                                <label class="form-check-label" for="vehicleThisMonth">This Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="vehicleLastMonth" name="dateRangeType" value="last_month">
                                                                                <label class="form-check-label" for="vehicleLastMonth">Last Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="vehicleCustom" name="dateRangeType" value="custom">
                                                                                <label class="form-check-label" for="vehicleCustom">Custom</label>
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Custom Date Range Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-week me-2"></i>Custom Date Range</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <label for="vehicleStartDate" class="form-label">Start Date</label>
                                                                        <input type="text" class="form-control datepicker" id="vehicleStartDate" name="startDate" placeholder="Select start date" disabled>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <label for="vehicleEndDate" class="form-label">End Date</label>
                                                                        <input type="text" class="form-control datepicker" id="vehicleEndDate" name="endDate" placeholder="Select end date" disabled>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Filters Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-filter me-2"></i>Optional Filters</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="vehicleCategoryFilter" class="form-label">Category</label>
                                                                            <select class="form-select" id="vehicleCategoryFilter" name="category">
                                                                                <option value="">All</option>
                                                                                <option value="Sedan">Sedan</option>
                                                                                <option value="SUV">SUV</option>
                                                                                <option value="Truck">Truck</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="vehicleAvailabilityFilter" class="form-label">Availability</label>
                                                                            <select class="form-select" id="vehicleAvailabilityFilter" name="availability">
                                                                                <option value="">All</option>
                                                                                <option value="1">Available</option>
                                                                                <option value="0">Not Available</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Submit Button -->
                                                    <div class="col-12 text-end">
                                                        <button type="submit" class="btn btn-primary">
                                                            <i class="fa-solid fa-file-export me-2"></i>Generate Report
                                                        </button>
                                                    </div>
                                                </div>
                                            </form>
                                        </div>
                                    </div>

                                    <%-- Payment Reports Tab --%>
                                    <div class="tab-pane fade" id="payment" role="tabpanel" aria-labelledby="payment-tab">
                                        <div class="report-form p-4">
                                            <div class="d-flex justify-content-between align-items-center mb-4">
                                                <h5 class="mb-0"><i class="fa-solid fa-money-bill-wave me-2"></i>Payment Reports</h5>
                                            </div>
                                            <form action="<%= request.getContextPath()%>/GenerateReport" method="post" target="_blank" id="paymentReportForm">
                                                <input type="hidden" name="reportCategory" value="payment">

                                                <div class="row g-4">
                                                    <!-- Report Type Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-list me-2"></i>Report Type</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="form-group">
                                                                    <select class="form-select" id="paymentReportType" name="reportType" required>
                                                                        <option value="">Select a report type</option>
                                                                        <option value="payment_details">Payment Details</option>
                                                                        <option value="payment_summary">Payment Summary</option>
                                                                        <option value="revenue_by_payment_type">Revenue by Payment Type</option>
                                                                    </select>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Duration Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-days me-2"></i>Duration</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="date-selection-group">
                                                                    <div class="row g-2">
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="paymentToday" name="dateRangeType" value="today" required>
                                                                                <label class="form-check-label" for="paymentToday">Today</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="paymentYesterday" name="dateRangeType" value="yesterday">
                                                                                <label class="form-check-label" for="paymentYesterday">Yesterday</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="paymentLast7Days" name="dateRangeType" value="last_7_days">
                                                                                <label class="form-check-label" for="paymentLast7Days">Last 7 Days</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="paymentThisMonth" name="dateRangeType" value="this_month">
                                                                                <label class="form-check-label" for="paymentThisMonth">This Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="paymentLastMonth" name="dateRangeType" value="last_month">
                                                                                <label class="form-check-label" for="paymentLastMonth">Last Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="paymentCustom" name="dateRangeType" value="custom">
                                                                                <label class="form-check-label" for="paymentCustom">Custom</label>
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Custom Date Range Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-week me-2"></i>Custom Date Range</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <label for="paymentStartDate" class="form-label">Start Date</label>
                                                                        <input type="text" class="form-control datepicker" id="paymentStartDate" name="startDate" placeholder="Select start date" disabled>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <label for="paymentEndDate" class="form-label">End Date</label>
                                                                        <input type="text" class="form-control datepicker" id="paymentEndDate" name="endDate" placeholder="Select end date" disabled>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Filters Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-filter me-2"></i>Optional Filters</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="paymentTypeFilter" class="form-label">Payment Type</label>
                                                                            <select class="form-select" id="paymentTypeFilter" name="paymentType">
                                                                                <option value="">All</option>
                                                                                <option value="Credit Card">Credit Card</option>
                                                                                <option value="Debit Card">Debit Card</option>
                                                                                <option value="Cash">Cash</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="paymentStatusFilter" class="form-label">Payment Status</label>
                                                                            <select class="form-select" id="paymentStatusFilter" name="paymentStatus">
                                                                                <option value="">All</option>
                                                                                <option value="Paid">Paid</option>
                                                                                <option value="Pending">Pending</option>
                                                                                <option value="Refunded">Refunded</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Submit Button -->
                                                    <div class="col-12 text-end">
                                                        <button type="submit" class="btn btn-primary">
                                                            <i class="fa-solid fa-file-export me-2"></i>Generate Report
                                                        </button>
                                                    </div>
                                                </div>
                                            </form>
                                        </div>
                                    </div>

                                    <%-- Maintenance Reports Tab --%>
                                    <div class="tab-pane fade" id="maintenance" role="tabpanel" aria-labelledby="maintenance-tab">
                                        <div class="report-form p-4">
                                            <div class="d-flex justify-content-between align-items-center mb-4">
                                                <h5 class="mb-0"><i class="fa-solid fa-wrench me-2"></i>Maintenance Reports</h5>
                                            </div>
                                            <form action="<%= request.getContextPath()%>/GenerateReport" method="post" target="_blank" id="maintenanceReportForm">
                                                <input type="hidden" name="reportCategory" value="maintenance">

                                                <div class="row g-4">
                                                    <!-- Report Type Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-list me-2"></i>Report Type</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="form-group">
                                                                    <select class="form-select" id="maintenanceReportType" name="reportType" required>
                                                                        <option value="">Select a report type</option>
                                                                        <option value="maintenance_schedule">Maintenance Schedule</option>
                                                                        <option value="maintenance_history">Maintenance History</option>
                                                                        <option value="cost_analysis">Maintenance Cost Analysis</option>
                                                                    </select>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Duration Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-days me-2"></i>Duration</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="date-selection-group">
                                                                    <div class="row g-2">
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="maintenanceThisMonth" name="dateRangeType" value="this_month" required>
                                                                                <label class="form-check-label" for="maintenanceThisMonth">This Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="maintenanceLastMonth" name="dateRangeType" value="last_month">
                                                                                <label class="form-check-label" for="maintenanceLastMonth">Last Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="maintenanceCustom" name="dateRangeType" value="custom">
                                                                                <label class="form-check-label" for="maintenanceCustom">Custom</label>
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Custom Date Range Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-week me-2"></i>Custom Date Range</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <label for="maintenanceStartDate" class="form-label">Start Date</label>
                                                                        <input type="text" class="form-control datepicker" id="maintenanceStartDate" name="startDate" placeholder="Select start date" disabled>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <label for="maintenanceEndDate" class="form-label">End Date</label>
                                                                        <input type="text" class="form-control datepicker" id="maintenanceEndDate" name="endDate" placeholder="Select end date" disabled>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Filters Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-filter me-2"></i>Optional Filters</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="maintenanceVehicleFilter" class="form-label">Vehicle</label>
                                                                            <select class="form-select" id="maintenanceVehicleFilter" name="vehicleId">
                                                                                <option value="">All Vehicles</option>
                                                                                <option value="1">Vehicle Model 1</option>
                                                                                <option value="2">Vehicle Model 2</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="maintenanceStatusFilter" class="form-label">Status</label>
                                                                            <select class="form-select" id="maintenanceStatusFilter" name="maintenanceStatus">
                                                                                <option value="">All</option>
                                                                                <option value="Pending">Pending</option>
                                                                                <option value="Completed">Completed</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Submit Button -->
                                                    <div class="col-12 text-end">
                                                        <button type="submit" class="btn btn-primary">
                                                            <i class="fa-solid fa-file-export me-2"></i>Generate Report
                                                        </button>
                                                    </div>
                                                </div>
                                            </form>
                                        </div>
                                    </div>

                                    <%-- User Reports Tab --%>
                                    <div class="tab-pane fade" id="user" role="tabpanel" aria-labelledby="user-tab">
                                        <div class="report-form p-4">
                                            <div class="d-flex justify-content-between align-items-center mb-4">
                                                <h5 class="mb-0"><i class="fa-solid fa-users me-2"></i>User Reports</h5>
                                            </div>
                                            <form action="<%= request.getContextPath()%>/GenerateReport" method="post" target="_blank" id="userReportForm">
                                                <input type="hidden" name="reportCategory" value="user">

                                                <div class="row g-4">
                                                    <!-- Report Type Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-list me-2"></i>Report Type</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="form-group">
                                                                    <select class="form-select" id="userReportType" name="reportType" required>
                                                                        <option value="">Select a report type</option>
                                                                        <option value="detailed_registrations">Detailed Registrations</option>
                                                                        <option value="summary">User Summary</option>
                                                                    </select>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Duration Section -->
                                                    <div class="col-md-6">
                                                        <div class="card h-100">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-days me-2"></i>Duration</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="date-selection-group">
                                                                    <div class="row g-2">
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="userThisMonth" name="dateRangeType" value="this_month" required>
                                                                                <label class="form-check-label" for="userThisMonth">This Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="userLastMonth" name="dateRangeType" value="last_month">
                                                                                <label class="form-check-label" for="userLastMonth">Last Month</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="userLast7Days" name="dateRangeType" value="last_7_days">
                                                                                <label class="form-check-label" for="userLast7Days">Last 7 Days</label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="col-6">
                                                                            <div class="form-check">
                                                                                <input type="radio" class="form-check-input" id="userCustom" name="dateRangeType" value="custom">
                                                                                <label class="form-check-label" for="userCustom">Custom</label>
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Custom Date Range Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-calendar-week me-2"></i>Custom Date Range</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <label for="userStartDate" class="form-label">Start Date</label>
                                                                        <input type="text" class="form-control datepicker" id="userStartDate" name="startDate" placeholder="Select start date" disabled>
                                                                    </div>
                                                                    <div class="col-md-6">
                                                                        <label for="userEndDate" class="form-label">End Date</label>
                                                                        <input type="text" class="form-control datepicker" id="userEndDate" name="endDate" placeholder="Select end date" disabled>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Filters Section -->
                                                    <div class="col-12">
                                                        <div class="card">
                                                            <div class="card-header bg-light">
                                                                <h6 class="mb-0"><i class="fa-solid fa-filter me-2"></i>Optional Filters</h6>
                                                            </div>
                                                            <div class="card-body">
                                                                <div class="row g-3">
                                                                    <div class="col-md-6">
                                                                        <div class="form-group">
                                                                            <label for="userRoleFilter" class="form-label">User Role</label>
                                                                            <select class="form-select" id="userRoleFilter" name="role">
                                                                                <option value="">All</option>
                                                                                <option value="client">Client</option>
                                                                                <option value="administrator">Administrator</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Submit Button -->
                                                    <div class="col-12 text-end">
                                                        <button type="submit" class="btn btn-primary">
                                                            <i class="fa-solid fa-file-export me-2"></i>Generate Report
                                                        </button>
                                                    </div>
                                                </div>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Footer -->
                <jsp:include page="footer.jsp" />
            </div>
        </div>

        <!-- JavaScript Libraries -->
        <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
        <script src="https://code.jquery.com/ui/1.13.2/jquery-ui.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script src="lib/wow/wow.min.js"></script>
        <script src="lib/easing/easing.min.js"></script>
        <script src="lib/waypoints/waypoints.min.js"></script>
        <script src="lib/counterup/counterup.min.js"></script>
        <script src="lib/owlcarousel/owl.carousel.min.js"></script>

        <!-- Dashboard JavaScript -->
        <script src="js/dashboard.js"></script>

        <!-- Initialize Bootstrap Tabs and Datepickers -->
        <script>
                                                document.addEventListener('DOMContentLoaded', function () {
                                                    // Initialize all tabs
                                                    var triggerTabList = [].slice.call(document.querySelectorAll('#reportTabs button'))
                                                    triggerTabList.forEach(function (triggerEl) {
                                                        var tabTrigger = new bootstrap.Tab(triggerEl)
                                                        triggerEl.addEventListener('click', function (event) {
                                                            event.preventDefault()
                                                            tabTrigger.show()
                                                        })
                                                    })

                                                    // Show the first tab by default
                                                    var firstTab = document.querySelector('#reportTabs button')
                                                    var tab = new bootstrap.Tab(firstTab)
                                                    tab.show()

                                                    // Initialize datepickers
                                                    $(".datepicker").datepicker({
                                                        dateFormat: 'yy-mm-dd',
                                                        changeMonth: true,
                                                        changeYear: true,
                                                        yearRange: 'c-10:c+10',
                                                        maxDate: new Date()
                                                    });

                                                    // Function to handle custom date range selection
                                                    function handleCustomDateRange(radioId, startDateId, endDateId) {
                                                        const radio = document.getElementById(radioId);
                                                        const startDate = document.getElementById(startDateId);
                                                        const endDate = document.getElementById(endDateId);

                                                        if (radio.checked) {
                                                            startDate.disabled = false;
                                                            endDate.disabled = false;
                                                            startDate.required = true;
                                                            endDate.required = true;
                                                        } else {
                                                            startDate.disabled = true;
                                                            endDate.disabled = true;
                                                            startDate.required = false;
                                                            endDate.required = false;
                                                            startDate.value = '';
                                                            endDate.value = '';
                                                        }
                                                    }

                                                    // Add event listeners for all custom date range radio buttons
                                                    const dateRangeGroups = {
                                                        'bookingCustom': ['bookingStartDate', 'bookingEndDate'],
                                                        'vehicleCustom': ['vehicleStartDate', 'vehicleEndDate'],
                                                        'paymentCustom': ['paymentStartDate', 'paymentEndDate'],
                                                        'maintenanceCustom': ['maintenanceStartDate', 'maintenanceEndDate'],
                                                        'userCustom': ['userStartDate', 'userEndDate']
                                                    };

                                                    Object.entries(dateRangeGroups).forEach(([radioId, [startDateId, endDateId]]) => {
                                                        const radio = document.getElementById(radioId);
                                                        if (radio) {
                                                            radio.addEventListener('change', () => handleCustomDateRange(radioId, startDateId, endDateId));
                                                    }
                                                    });
                                                });
        </script>
    </body>
</html>