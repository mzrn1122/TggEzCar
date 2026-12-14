<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.vehiclerental.db.AdminOperation"%>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.User" %>
<%@ page import="com.vehiclerental.db.Admin" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - User Management</title>
    <!-- Add Font Awesome CSS -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" integrity="sha512-DTOQO9RWCH3ppGqcWaEA1BIZOC6xxalwEsw9c2QQeAIftl+Vegovlnee1c9QX4TctnWMn13TZye+giMm8e2LwA==" crossorigin="anonymous" referrerpolicy="no-referrer" />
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
                        <h2 class="mb-4">User Management</h2>

                        <!-- Search and Add User Form -->
                        <form class="row g-3 mb-4">
                            <div class="col-md-6">
                                <input type="text" id="clientSearchInput" class="form-control" placeholder="Search users...">
                            </div>
                            <div class="col-md-2">
                                <button type="button" class="btn btn-primary" id="searchButton">
                                    <i class="fas fa-search"></i> Search
                                </button>
                            </div>
                            <div class="col-md-4">
                                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#addUserModal">
                                    <i class="fa-solid fa-plus me-2"></i>Add New User
                                </button>
                            </div>
                        </form>

                        <!-- Messages -->
                        <%
                            String message = (String) request.getAttribute("message");
                            String messageClass = (String) request.getAttribute("messageClass");
                            if (message != null && !message.isEmpty()) {
                        %>
                        <div class="alert <%= messageClass %> alert-dismissible fade show mb-4" role="alert">
                            <%= message %>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                        <% } %>

                        <!-- User Management Card -->
                        <div class="card shadow-sm">
                            <div class="card-body">
                                <ul class="nav nav-tabs" id="userTabs" role="tablist">
                                    <li class="nav-item">
                                        <a class="nav-link active" id="client-tab" data-toggle="tab" href="#client-users" role="tab" aria-controls="client-users" aria-selected="true">Client Users</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" id="admin-tab" data-toggle="tab" href="#admin-users" role="tab" aria-controls="admin-users" aria-selected="false">Admin Users</a>
                                    </li>
                                </ul>

                                <div class="tab-content mt-4" id="userTabsContent">
                                    <!-- Client Users Tab -->
                                    <div class="tab-pane fade show active" id="client-users" role="tabpanel" aria-labelledby="client-tab">
                                        <div class="table-responsive">
                                            <table class="table table-bordered table-hover" id="clientTable">
                                                <thead class="table-light">
                                                    <tr>
                                                        <th>User ID</th>
                                                        <th>Name</th>
                                                        <th>Email</th>
                                                        <th>Phone Number</th>
                                                        <th>Actions</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <%
                                                        AdminOperation adminOp = new AdminOperation();
                                                        List<Client> clientUsers = adminOp.getAllClientLevelUsers();

                                                        if (clientUsers != null && !clientUsers.isEmpty()) {
                                                            for (Client client : clientUsers) {
                                                    %>
                                                    <tr>
                                                        <td><%= client.getClientID()%></td>
                                                        <td><%= client.getName()%></td>
                                                        <td><%= client.getEmail()%></td>
                                                        <td><%= client.getPhoneNumber()%></td>
                                                        <td>
                                                            <div class="btn-group" role="group">
                                                                <a href="viewUserDetails.jsp?userID=<%= client.getClientID()%>" class="btn btn-info btn-sm" title="View Details">
                                                                    <i class="fas fa-eye"></i>
                                                                </a>
                                                                <a href="editUserForm.jsp?userID=<%= client.getClientID()%>" class="btn btn-warning btn-sm" title="Edit User">
                                                                    <i class="fas fa-edit"></i>
                                                                </a>
                                                                <form action="<%= request.getContextPath()%>/DeleteClient" method="post" class="d-inline" onsubmit="return confirmDelete();">
                                                                    <input type="hidden" name="clientID" value="<%= client.getClientID()%>">
                                                                    <button type="submit" class="btn btn-danger btn-sm" title="Delete User">
                                                                        <i class="fas fa-trash"></i>
                                                                    </button>
                                                                </form>
                                                            </div>
                                                        </td>
                                                    </tr>
                                                    <%
                                                        }
                                                    } else {
                                                    %>
                                                    <tr>
                                                        <td colspan="5" class="text-center">No client users found.</td>
                                                    </tr>
                                                    <%
                                                        }
                                                    %>
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>

                                    <!-- Admin Users Tab -->
                                    <div class="tab-pane fade" id="admin-users" role="tabpanel" aria-labelledby="admin-tab">
                                        <div class="table-responsive">
                                            <table class="table table-bordered table-hover" id="adminTable">
                                                <thead class="table-light">
                                                    <tr>
                                                        <th>Admin ID</th>
                                                        <th>User ID</th>
                                                        <th>Name</th>
                                                        <th>Email</th>
                                                        <th>Actions</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <%
                                                        List<Admin> adminUsers = adminOp.getAllAdminLevelUsers();

                                                        if (adminUsers != null && !adminUsers.isEmpty()) {
                                                            for (Admin admin : adminUsers) {
                                                    %>
                                                    <tr>
                                                        <td><%= admin.getAdminID()%></td>
                                                        <td><%= admin.getUserID()%></td>
                                                        <td><%= admin.getName()%></td>
                                                        <td><%= admin.getEmail()%></td>
                                                        <td>
                                                            <div class="btn-group" role="group">
                                                                <a href="viewAdminDetails.jsp?userID=<%= admin.getAdminID()%>" class="btn btn-info btn-sm" title="View Details">
                                                                    <i class="fas fa-eye"></i>
                                                                </a>
                                                                <a href="editAdminForm.jsp?userID=<%= admin.getAdminID()%>" class="btn btn-warning btn-sm" title="Edit Admin">
                                                                    <i class="fas fa-edit"></i>
                                                                </a>
                                                                <form action="DeleteAdmin" method="post" class="d-inline" onsubmit="return confirm('Are you sure you want to delete this user?');">
                                                                    <input type="hidden" name="adminID" value="<%= admin.getAdminID()%>">
                                                                    <button type="submit" class="btn btn-danger btn-sm" title="Delete Admin">
                                                                        <i class="fas fa-trash"></i>
                                                                    </button>
                                                                </form>
                                                            </div>
                                                        </td>
                                                    </tr>
                                                    <%
                                                        }
                                                    } else {
                                                    %>
                                                    <tr>
                                                        <td colspan="5" class="text-center">No admin users found.</td>
                                                    </tr>
                                                    <%
                                                        }
                                                    %>
                                                </tbody>
                                            </table>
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
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script src="lib/wow/wow.min.js"></script>
        <script src="lib/easing/easing.min.js"></script>
        <script src="lib/waypoints/waypoints.min.js"></script>
        <script src="lib/counterup/counterup.min.js"></script>
        <script src="lib/owlcarousel/owl.carousel.min.js"></script>

        <!-- Dashboard JavaScript -->
        <script src="js/dashboard.js"></script>
        
        <!-- User Management JavaScript -->
        <script>
            // Initialize Bootstrap components
            document.addEventListener('DOMContentLoaded', function() {
                // Initialize all modals
                var modals = document.querySelectorAll('.modal');
                modals.forEach(function(modal) {
                    new bootstrap.Modal(modal);
                });

                // Initialize Bootstrap tabs
                var triggerTabList = [].slice.call(document.querySelectorAll('#userTabs a'))
                triggerTabList.forEach(function(triggerEl) {
                    var tabTrigger = new bootstrap.Tab(triggerEl)
                    triggerEl.addEventListener('click', function(event) {
                        event.preventDefault()
                        tabTrigger.show()
                    })
                })

                // Search functionality
                const searchInput = document.getElementById('clientSearchInput');
                const searchButton = document.getElementById('searchButton');
                const clientTable = document.getElementById('clientTable');
                const adminTable = document.getElementById('adminTable');
                
                function performSearch() {
                    const searchValue = searchInput.value.toLowerCase();
                    
                    // Search in client table
                    const clientRows = clientTable.getElementsByTagName('tr');
                    for (let i = 1; i < clientRows.length; i++) {
                        const row = clientRows[i];
                        const cells = row.getElementsByTagName('td');
                        let found = false;

                        for (let j = 0; j < cells.length - 1; j++) {
                            const cell = cells[j];
                            if (cell.textContent.toLowerCase().includes(searchValue)) {
                                found = true;
                                break;
                            }
                        }
                        row.style.display = found ? '' : 'none';
                    }

                    // Search in admin table
                    const adminRows = adminTable.getElementsByTagName('tr');
                    for (let i = 1; i < adminRows.length; i++) {
                        const row = adminRows[i];
                        const cells = row.getElementsByTagName('td');
                        let found = false;

                        for (let j = 0; j < cells.length - 1; j++) {
                            const cell = cells[j];
                            if (cell.textContent.toLowerCase().includes(searchValue)) {
                                found = true;
                                break;
                            }
                        }
                        row.style.display = found ? '' : 'none';
                    }
                }

                // Add event listeners
                searchInput.addEventListener('keyup', performSearch);
                searchButton.addEventListener('click', performSearch);

                // Function to show messages
                window.showMessage = function(message, type = 'info') {
                    const messageDiv = document.getElementById('div_message');
                    const messageText = document.getElementById('message_text');
                    messageDiv.className = `alert alert-${type} alert-dismissible fade show mb-4`;
                    messageText.textContent = message;
                    messageDiv.style.display = 'block';
                }

                // Function to confirm delete
                window.confirmDelete = function() {
                    return confirm('Are you sure you want to delete this user?');
                }
            });
        </script>

        <!-- Modal for Adding New User -->
        <div class="modal fade" id="addUserModal" tabindex="-1" aria-labelledby="addUserModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-lg modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header bg-light">
                        <h5 class="modal-title" id="addUserModalLabel">
                            <i class="fa-solid fa-user-plus me-2"></i>Add New User
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form action="<%= request.getContextPath()%>/RegisterWalkIn" method="post" id="addUserForm">
                            <div class="row g-4">
                                <!-- Username -->
                                <div class="col-md-6">
                                    <div class="form-group">
                                        <label for="userName" class="form-label">Username</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-user"></i></span>
                                            <input type="text" class="form-control" id="userName" name="username" placeholder="Enter username" required>
                                        </div>
                                    </div>
                                </div>

                                <!-- Role -->
                                <div class="col-md-6">
                                    <div class="form-group">
                                        <label for="userRole" class="form-label">Role</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-user-tag"></i></span>
                                            <select class="form-select" id="userRole" name="role" required>
                                                <option value="Client" selected>Client</option>
                                                <option value="Administrator">Administrator</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <!-- Password -->
                                <div class="col-md-6">
                                    <div class="form-group">
                                        <label for="userPassword" class="form-label">Password</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-lock"></i></span>
                                            <input type="text" class="form-control" id="userPassword" name="password" value="Temp123!" readonly>
                                            <button class="btn btn-outline-secondary" type="button" id="copyPassword" title="Copy password">
                                                <i class="fa-solid fa-copy"></i>
                                            </button>
                                        </div>
                                        <small class="text-muted">Temporary password for first login</small>
                                    </div>
                                </div>

                                <!-- Email -->
                                <div class="col-md-6">
                                    <div class="form-group">
                                        <label for="userEmail" class="form-label">Email</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-envelope"></i></span>
                                            <input type="email" class="form-control" id="userEmail" name="email" placeholder="Enter email" required>
                                        </div>
                                    </div>
                                </div>

                                <!-- Full Name -->
                                <div class="col-md-6">
                                    <div class="form-group">
                                        <label for="fullName" class="form-label">Full Name</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-id-card"></i></span>
                                            <input type="text" class="form-control" id="fullName" name="full-name" placeholder="Enter full name" required>
                                        </div>
                                    </div>
                                </div>

                                <!-- Address -->
                                <div class="col-12">
                                    <div class="form-group">
                                        <label for="address" class="form-label">Address</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-location-dot"></i></span>
                                            <textarea class="form-control" id="address" name="address" rows="3" placeholder="Enter address" required></textarea>
                                        </div>
                                    </div>
                                </div>

                                <!-- Phone Number -->
                                <div class="col-12">
                                    <div class="form-group">
                                        <label for="phoneNumber" class="form-label">Phone Number</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="fa-solid fa-phone"></i></span>
                                            <input type="tel" class="form-control" id="phoneNumber" name="phone-number" placeholder="Enter phone number" required>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="modal-footer bg-light mt-4">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fa-solid fa-times me-2"></i>Cancel
                                </button>
                                <button type="submit" class="btn btn-primary">
                                    <i class="fa-solid fa-user-plus me-2"></i>Add User
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <!-- JavaScript for Modal Functionality -->
        <script>
            // Copy password to clipboard
            document.getElementById('copyPassword').addEventListener('click', function() {
                const passwordInput = document.getElementById('userPassword');
                passwordInput.select();
                document.execCommand('copy');
                
                // Show feedback
                const originalText = this.innerHTML;
                this.innerHTML = '<i class="fa-solid fa-check"></i>';
                setTimeout(() => {
                    this.innerHTML = originalText;
                }, 2000);
            });

            // Form validation
            document.getElementById('addUserForm').addEventListener('submit', function(e) {
                const email = document.getElementById('userEmail').value;
                const phone = document.getElementById('phoneNumber').value;
                
                // Basic email validation
                const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                if (!emailRegex.test(email)) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return;
                }
                
                // Basic phone validation (allows numbers, spaces, dashes, and parentheses)
                const phoneRegex = /^[\d\s\-\(\)]+$/;
                if (!phoneRegex.test(phone)) {
                    e.preventDefault();
                    alert('Please enter a valid phone number');
                    return;
                }
            });
        </script>
    </body>
</html>