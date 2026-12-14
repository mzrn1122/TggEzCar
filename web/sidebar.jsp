<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" buffer="16kb" autoFlush="true" %>
<%@ page import="com.vehiclerental.db.Admin" %>
<%@ page import="com.vehiclerental.db.User" %>
<%
    // Retrieve admin and user objects from the session
    Admin admin = (Admin) session.getAttribute("admin");
    User user = (User) session.getAttribute("user");

    // --- Admin Session Validation ---
    if (admin == null || user == null || session.isNew()) {
        // Set error message for the login page
        request.setAttribute("errorMessage", "Your admin session has expired or is invalid. Please log in again.");

        try {
            // Forward to admin login page
            request.getRequestDispatcher("/index.jsp").forward(request, response);
        } catch (IllegalStateException e) {
            // Log the error for debugging
            java.util.logging.Logger.getLogger("user-management.jsp").severe("Failed to forward: " + e.getMessage());
            // Fallback to redirect if forward fails due to committed response
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
        return; // Stop further processing
    }
    // --- End Admin Session Validation ---

    // Retrieve admin details for display
    String adminName = admin.getName();
    String profilePicturePath = admin.getProfileImagePath() != null && !admin.getProfileImagePath().isEmpty()
            ? admin.getProfileImagePath()
            : "/images/profile/default_profile.jpg";
%>

<nav id="sidebar" class="bg-dark">
    <div class="sidebar-header">
        <div class="d-flex align-items-center mb-3">
            <img src="<%= request.getContextPath()%>/<%= profilePicturePath%>" alt="Admin Profile" class="rounded-circle me-2" style="width: 40px; height: 40px; object-fit: cover;">
            <div>
                <h3 class="text-white mb-0"><i class="fa fa-car me-2"></i>TggEzCar</h3>
                <small class="text-light"><%= adminName%></small>
            </div>
        </div>
    </div>

    <ul class="list-unstyled components">
        <li id="dashboard-li">
            <a href="dashboard.jsp" class="d-flex align-items-center text-white">
                <i class="fas fa-tachometer-alt me-3"></i>
                <span>Dashboard</span>
            </a>
        </li>   
        <li id="profile-li">
            <a href="admin-profile.jsp" class="d-flex align-items-center text-white">
                <i class="fas fa-user me-3"></i>
                <span>My Profile</span>
            </a>
        </li>
        <li id="user-management-li">
            <a href="user-management.jsp" class="d-flex align-items-center text-white">
                <i class="fas fa-users me-3"></i>
                <span>User Management</span>
            </a>
        </li>
        <li id="vehicle-management-li">
            <a href="#vehicleSubmenu" data-bs-toggle="collapse" class="d-flex align-items-center text-white">
                <i class="fas fa-car me-3"></i>
                <span>Vehicle Management</span>
                <i class="fas fa-chevron-down ms-auto"></i>
            </a>
            <ul class="collapse list-unstyled" id="vehicleSubmenu">
                <li id="view-vehicles-li">
                    <a href="vehicleManagement.jsp" class="text-white ps-4">
                        <i class="fas fa-list me-2"></i>View Vehicles
                    </a>
                </li>
                <li id="add-vehicle-li">
                    <a href="addVehicle.jsp" class="text-white ps-4">
                        <i class="fas fa-plus me-2"></i>Add Vehicle
                    </a>
                </li>
            </ul>
        </li>
        <li id="maintenance-li">
            <a href="maintenance" class="d-flex align-items-center text-white">
                <i class="fas fa-tools me-3"></i>
                <span>Maintenance</span>
            </a>
        </li>
        <li id="booking-management-li">
            <a href="admin-bookings.jsp" class="d-flex align-items-center text-white">
                <i class="fas fa-calendar-alt me-3"></i>
                <span>Booking Management</span>
            </a>
        </li>
        <li id="payment-verification-li">
            <a href="adminPayments.jsp" class="d-flex align-items-center text-white">
                <i class="fas fa-money-bill-wave me-3"></i>
                <span>Payment Verification</span>
            </a>
        </li>
        <li id="reports-li">
            <a href="reports.jsp" class="d-flex align-items-center text-white">
                <i class="fas fa-chart-bar me-3"></i>
                <span>Reports</span>
            </a>
        </li>
    </ul>
</nav>

<style>
    #sidebar {
        min-width: 250px;
        max-width: 250px;
        min-height: 100vh;
        transition: all 0.3s;
    }

    #sidebar.active {
        margin-left: -250px;
    }

    #sidebar .sidebar-header {
        padding: 20px;
        background: #0F172B;
    }

    #sidebar ul.components {
        padding: 20px 0;
    }

    #sidebar ul li a {
        padding: 10px 20px;
        font-size: 1.1em;
        display: block;
        text-decoration: none;
        transition: all 0.3s;
    }

    #sidebar ul li a:hover {
        background: #0F172B;
    }

    #sidebar ul li.active > a {
        background: #0F172B;
    }

    #sidebar ul ul a {
        font-size: 0.9em !important;
        padding-left: 30px !important;
    }

    @media (max-width: 768px) {
        #sidebar {
            margin-left: -250px;
        }
        #sidebar.active {
            margin-left: 0;
        }
    }
</style>

<script>
    $(document).ready(function () {
        $('#sidebarCollapse').on('click', function () {
            $('#sidebar').toggleClass('active');
        });

        // Function to set active menu item
        function setActiveMenuItem() {
            // Get current page URL
            var currentPage = window.location.pathname.split('/').pop();

            // Remove 'active' class from all menu items
            $('#sidebar li').removeClass('active');

            // Map of page URLs to their corresponding menu item IDs
            var pageToMenuMap = {
                'dashboard.jsp': 'dashboard-li',
                'admin-profile.jsp': 'profile-li',
                'user-management.jsp': 'view-users-li',
                'vehicleManagement.jsp': 'view-vehicles-li',
                'addVehicle.jsp': 'add-vehicle-li',
                'maintenance': 'view-maintenance-li',
                'bookings': 'view-bookings-li',
                'newBooking': 'new-booking-li',
                'payments': 'view-payments-li',
                'verifyPayment': 'verify-payment-li',
                'reports.jsp': 'reports-li'
            };

            // Set active class for the current page
            if (pageToMenuMap[currentPage]) {
                $('#' + pageToMenuMap[currentPage]).addClass('active');

                // If it's a submenu item, also expand the parent menu
                var parentMenu = $('#' + pageToMenuMap[currentPage]).closest('ul').attr('id');
                if (parentMenu) {
                    $('#' + parentMenu).addClass('show');
                    $('#' + parentMenu).prev('a').attr('aria-expanded', 'true');
                }
            }
        }

        // Call the function when page loads
        setActiveMenuItem();
    });
</script>