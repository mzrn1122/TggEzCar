<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" buffer="16kb" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.vehiclerental.db.User" %>
<%@ page import="com.vehiclerental.db.DashboardDao" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.logging.Logger" %>
<%@ page import="java.util.logging.Level" %>

<%
    Logger logger = Logger.getLogger("index.jsp");

    DashboardDao dao = new DashboardDao();
    DecimalFormat currencyFormat = new DecimalFormat("#,##0.00");

    int totalBookings = 0;
    int completedBookings = 0;
    int pendingBookings = 0;
    int cancelledBookings = 0;
    double totalRevenue = 0.0;
    int totalVehicles = 0;
    int availableVehicles = 0;
    int totalClients = 0;

    boolean hasError = false;
    String errorMessage = "";

    try {
        totalBookings = dao.getTotalBookings();
        completedBookings = dao.getBookingsByStatus("Completed");
        pendingBookings = dao.getBookingsByStatus("Pending");
        cancelledBookings = dao.getBookingsByStatus("Cancelled");
        totalRevenue = dao.getTotalRevenue();
        totalVehicles = dao.getTotalVehicles();
        availableVehicles = dao.getAvailableVehicles();
        totalClients = dao.getTotalClients();
    } catch (Exception e) {
        logger.log(Level.SEVERE, "Error fetching dashboard data", e);
        hasError = true;
        errorMessage = "An error occurred while loading dashboard data. Please try again later.";
    }
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <style>
            .stats-section {
                margin-bottom: 2rem;
            }
            .stats-section h3 {
                font-size: 1.25rem;
                color: #333;
                font-weight: 600;
                margin-bottom: 1rem;
            }
            .stats-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
                gap: 1.5rem;
            }
            .dashboard-card {
                background-color: #fff;
                border: 1px solid #dee2e6;
                border-radius: 8px;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
                padding: 1.5rem;
                transition: transform 0.1s ease-in-out;
                display: flex;
                align-items: center;
                text-align: left;
            }
            .dashboard-card:hover {
                transform: scale(1.02);
                box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
            }
            .dashboard-card .icon {
                font-size: 2rem;
                color: #2563eb;
                margin-right: 1rem;
            }
            .card-content {
                flex-grow: 1;
            }
            .card-title {
                font-size: 1.1rem;
                font-weight: 600;
                color: #34495e;
                margin-bottom: 0.3rem;
            }
            .card-value {
                font-size: 1.5rem;
                font-weight: 700;
                color: #2563eb;
            }
            .card-value.large {
                font-size: 2rem;
            }
            .search-box {
                position: relative;
                max-width: 300px;
            }
            .search-box input {
                padding: 0.6rem 1rem 0.6rem 2.2rem;
                border: 1px solid #ced4da;
                border-radius: 0.375rem;
                width: 100%;
                font-size: 0.9rem;
                transition: border-color 0.2s;
            }
            .search-box input:focus {
                border-color: #007bff;
                outline: none;
            }
            .search-box i {
                position: absolute;
                left: 0.75rem;
                top: 50%;
                transform: translateY(-50%);
                color: #6c757d;
            }
            .dashboard-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 2rem;
            }
            .dashboard-header h2 {
                font-size: 1.75rem;
                color: #333;
                font-weight: 700;
                margin: 0;
            }
            .alert {
                padding: 1rem;
                margin-bottom: 1.5rem;
                border: 1px solid transparent;
                border-radius: 0.375rem;
            }
            .alert-danger {
                color: #721c24;
                background-color: #f8d7da;
                border-color: #f5c6cb;
            }
            .timestamp {
                font-size: 0.9rem;
                color: #7f8c8d;
                text-align: right;
                margin-top: 1rem;
            }
            .hidden {
                display: none !important;
            }
            .row {
                margin-bottom: 1.5rem;
            }
            .card {
                border: none;
                border-radius: 0.25rem;
                box-shadow: 0 0.15rem 1.75rem 0 rgba(58, 59, 69, 0.1);
            }
            .card-header {
                background-color: #fff;
                border-bottom: 1px solid #dee2e6;
                padding: 1rem;
            }
            .card-header h6 {
                margin: 0;
                font-weight: 600;
                color: #4e73df;
            }
            .card-body {
                padding: 1rem;
            }
            .border-left-primary {
                border-left: 4px solid #4e73df;
            }
            .border-left-success {
                border-left: 4px solid #1cc88a;
            }
            .border-left-info {
                border-left: 4px solid #36b9cc;
            }
            .border-left-danger {
                border-left: 4px solid #e74a3b;
            }
            @media (max-width: 768px) {
                .stats-grid {
                    grid-template-columns: 1fr;
                }
                .dashboard-card {
                    padding: 1rem;
                }
                .dashboard-header {
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 1rem;
                }
                .search-box {
                    max-width: 100%;
                }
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
                        <div class="dashboard-header">
                            <h2>Admin Dashboard</h2>
                            <div class="search-box">
                                <i class="fas fa-search"></i>
                                <input type="text" id="searchInput" placeholder="Search dashboard..." class="form-control">
                            </div>
                        </div>

                        <c:if test="${hasError}">
                            <div class="alert alert-danger" role="alert">
                                <%= errorMessage%>
                            </div>
                        </c:if>

                        <!-- Key Metrics Section -->
                        <div class="row">
                            <div class="col-xl-3 col-md-6 mb-4">
                                <div class="card border-left-primary">
                                    <div class="card-body">
                                        <div class="row no-gutters align-items-center">
                                            <div class="col mr-2">
                                                <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">Total Vehicles</div>
                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= totalVehicles%></div>
                                            </div>
                                            <div class="col-auto">
                                                <i class="fas fa-car fa-2x text-gray-300"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="col-xl-3 col-md-6 mb-4">
                                <div class="card border-left-success">
                                    <div class="card-body">
                                        <div class="row no-gutters align-items-center">
                                            <div class="col mr-2">
                                                <div class="text-xs font-weight-bold text-success text-uppercase mb-1">Active Rentals</div>
                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= pendingBookings + completedBookings%></div>
                                            </div>
                                            <div class="col-auto">
                                                <i class="fas fa-key fa-2x text-gray-300"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="col-xl-3 col-md-6 mb-4">
                                <div class="card border-left-info">
                                    <div class="card-body">
                                        <div class="row no-gutters align-items-center">
                                            <div class="col mr-2">
                                                <div class="text-xs font-weight-bold text-info text-uppercase mb-1">Total Clients</div>
                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= totalClients%></div>
                                            </div>
                                            <div class="col-auto">
                                                <i class="fas fa-users fa-2x text-gray-300"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="col-xl-3 col-md-6 mb-4">
                                <div class="card border-left-warning">
                                    <div class="card-body">
                                        <div class="row no-gutters align-items-center">
                                            <div class="col mr-2">
                                                <div class="text-xs font-weight-bold text-warning text-uppercase mb-1">Total Revenue</div>
                                                <div class="h5 mb-0 font-weight-bold text-gray-800">RM <%= currencyFormat.format(totalRevenue)%></div>
                                            </div>
                                            <div class="col-auto">
                                                <i class="fas fa-dollar-sign fa-2x text-gray-300"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Booking Overview Section -->
                        <div class="row">
                            <div class="col-12">
                                <div class="card">
                                    <div class="card-header">
                                        <h6 class="m-0 font-weight-bold text-primary">Booking Overview</h6>
                                    </div>
                                    <div class="card-body">
                                        <div class="row">
                                            <div class="col-xl-3 col-md-6 mb-4">
                                                <div class="card border-left-primary">
                                                    <div class="card-body">
                                                        <div class="row no-gutters align-items-center">
                                                            <div class="col mr-2">
                                                                <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">Total Bookings</div>
                                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= totalBookings%></div>
                                                            </div>
                                                            <div class="col-auto">
                                                                <i class="fas fa-book fa-2x text-gray-300"></i>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-xl-3 col-md-6 mb-4">
                                                <div class="card border-left-success">
                                                    <div class="card-body">
                                                        <div class="row no-gutters align-items-center">
                                                            <div class="col mr-2">
                                                                <div class="text-xs font-weight-bold text-success text-uppercase mb-1">Completed Bookings</div>
                                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= completedBookings%></div>
                                                            </div>
                                                            <div class="col-auto">
                                                                <i class="fas fa-check-circle fa-2x text-gray-300"></i>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-xl-3 col-md-6 mb-4">
                                                <div class="card border-left-info">
                                                    <div class="card-body">
                                                        <div class="row no-gutters align-items-center">
                                                            <div class="col mr-2">
                                                                <div class="text-xs font-weight-bold text-info text-uppercase mb-1">Pending Bookings</div>
                                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= pendingBookings%></div>
                                                            </div>
                                                            <div class="col-auto">
                                                                <i class="fas fa-clock fa-2x text-gray-300"></i>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-xl-3 col-md-6 mb-4">
                                                <div class="card border-left-danger">
                                                    <div class="card-body">
                                                        <div class="row no-gutters align-items-center">
                                                            <div class="col mr-2">
                                                                <div class="text-xs font-weight-bold text-danger text-uppercase mb-1">Cancelled Bookings</div>
                                                                <div class="h5 mb-0 font-weight-bold text-gray-800"><%= cancelledBookings%></div>
                                                            </div>
                                                            <div class="col-auto">
                                                                <i class="fas fa-times-circle fa-2x text-gray-300"></i>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Quick Actions Section -->
                        <div class="row">
                            <div class="col-12">
                                <div class="card">
                                    <div class="card-header">
                                        <h6 class="m-0 font-weight-bold text-primary">Quick Actions</h6>
                                    </div>
                                    <div class="card-body">
                                        <div class="list-group">
                                            <a href="vehicleManagement.jsp" class="list-group-item list-group-item-action">
                                                <i class="fas fa-car me-2"></i>Manage Vehicles
                                            </a>
                                            <a href="user-management.jsp" class="list-group-item list-group-item-action">
                                                <i class="fas fa-users me-2"></i>Manage Users
                                            </a>
                                            <a href="reports.jsp" class="list-group-item list-group-item-action">
                                                <i class="fas fa-chart-bar me-2"></i>View Reports
                                            </a>
                                            <a href="admin-bookings.jsp" class="list-group-item list-group-item-action">
                                                <i class="fas fa-key me-2"></i>Manage Rentals
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="timestamp">Last updated: <%= new SimpleDateFormat("yyyy-MM-dd hh:mm a z").format(new Date())%></div>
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
            document.addEventListener('DOMContentLoaded', function () {
                const searchInput = document.getElementById('searchInput');
                const dashboardCards = document.querySelectorAll('.dashboard-card');
                searchInput.addEventListener('input', function () {
                    const searchText = this.value.toLowerCase();
                    dashboardCards.forEach(card => {
                        const text = card.textContent.toLowerCase();
                        if (text.includes(searchText)) {
                            card.classList.remove('hidden');
                        } else {
                            card.classList.add('hidden');
                        }
                    });
                });
            });
        </script>
    </body>
</html>