<%@page import="com.vehiclerental.db.Admin"%>
<%@ page contentType="text/html" pageEncoding="UTF-8" buffer="16kb" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Maintenance Management</title>
    </head>

    <body>
        <div class="wrapper">
            <!-- Sidebar -->
            <jsp:include page="sidebar.jsp" />

            <!-- Main Content -->
            <div class="main-content">
                <!-- Top Navigation -->
                <nav class="navbar navbar-expand-lg bg-white navbar-light shadow sticky-top p-0">
                    <div class="container-fluid">
                        <button type="button" class="btn btn-primary" id="sidebarCollapse">
                            <i class="fas fa-bars"></i>
                        </button>
                        <div class="d-flex align-items-center">
                            <div class="dropdown">
                                <button class="btn btn-link dropdown-toggle" type="button" id="userDropdown" data-bs-toggle="dropdown" aria-expanded="false">
                                    <i class="fas fa-user-circle fa-2x"></i>
                                </button>
                                <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="userDropdown">
                                    <li><a class="dropdown-item" href="#"><i class="fas fa-user me-2"></i>Profile</a></li>
                                    <li><a class="dropdown-item" href="#"><i class="fas fa-cog me-2"></i>Settings</a></li>
                                    <li><hr class="dropdown-divider"></li>
                                    <li><a class="dropdown-item" href="#"><i class="fas fa-sign-out-alt me-2"></i>Logout</a></li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </nav>

                <!-- Main Content Area -->
                <div class="content-wrapper">
                    <div class="container-fluid">
                        <div class="row mb-4">
                            <div class="col-12">
                                <h2>Maintenance Management</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="index.html">Home</a></li>
                                        <li class="breadcrumb-item active">Maintenance Management</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Store messages in variables to defer output -->
                        <c:set var="alertMessages" scope="request">
                            <c:if test="${not empty sessionScope.message}">
                                <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show" role="alert">
                                    <i class="fas ${sessionScope.messageType eq 'success' ? 'fa-check-circle' : 'fa-exclamation-circle'} me-2"></i>
                                    ${sessionScope.message}
                                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                </div>
                            </c:if>
                                <c:if test="${not empty sessionScope.successMessage}">
                                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                                        <i class="fas fa-check-circle me-2"></i>${sessionScope.successMessage}
                                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                    </div>
                                </c:if>
                                <c:if test="${not empty sessionScope.errorMessage}">
                                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                        <i class="fas fa-exclamation-circle me-2"></i>${sessionScope.errorMessage}
                                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                    </div>
                                </c:if>
                                <c:if test="${not empty param.message}">
                                    <div class="alert alert-${param.messageType} alert-dismissible fade show" role="alert">
                                        <i class="fas ${param.messageType eq 'success' ? 'fa-check-circle' : 'fa-exclamation-circle'} me-2"></i>
                                        ${param.message}
                                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                    </div>
                                </c:if>
                            </c:set>

                        <!-- Output alerts after session cleanup -->
                        <c:remove var="message" scope="session" />
                        <c:remove var="messageType" scope="session" />
                        <c:remove var="successMessage" scope="session" />
                        <c:remove var="errorMessage" scope="session" />
                        ${alertMessages}

                        <!-- Maintenance Records Card -->
                        <div class="card mb-4">
                            <div class="card-header bg-white">
                                <div class="d-flex justify-content-between align-items-center">
                                    <h5 class="mb-0"><i class="fas fa-tools me-2"></i>Maintenance Records</h5>
                                    <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addMaintenanceModal">
                                        <i class="fas fa-plus me-2"></i>Add New Record
                                    </button>
                                </div>
                            </div>
                            <div class="card-body">
                                <div class="table-responsive">
                                    <form method="get" id="filterForm" class="row mb-3">
                                        <div class="col-md-8">
                                            <input type="text" id="globalSearch" class="form-control" placeholder="Search across all columns..." name="search">
                                        </div>
                                        <div class="col-md-2">
                                            <button type="submit" class="btn btn-danger w-100"><i class="fas fa-search me-1"></i>Search</button>
                                        </div>
                                        <div class="col-md-2">
                                            <a href="maintenance" class="btn btn-secondary w-100"><i class="fas fa-sync-alt me-1"></i>Reset</a>
                                        </div>
                                    </form>

                                    <table class="table table-hover" id="maintenanceTable">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Maintenance ID</th>
                                                <th>Vehicle ID</th>
                                                <th>Maintenance Date</th>
                                                <th>Description</th>
                                                <th>Cost</th>
                                                <th>Status</th>
                                                <th>Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="maintenance" items="${maintenanceList}">
                                                <tr>
                                                    <td>${maintenance.maintenanceID}</td>
                                                    <td>${maintenance.vehicleID}</td>
                                                    <td>${maintenance.maintenanceDate}</td>
                                                    <td>${maintenance.maintenanceDescription}</td>
                                                    <td>RM ${maintenance.maintenanceCost}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${maintenance.maintenanceStatus eq 'Completed'}">
                                                                <span class="badge bg-success">Completed</span>
                                                            </c:when>
                                                            <c:when test="${maintenance.maintenanceStatus eq 'Pending'}">
                                                                <span class="badge bg-warning text-dark">Pending</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary">${maintenance.maintenanceStatus}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>    
                                                        <div class="btn-group">
                                                            <c:choose>
                                                                <c:when test="${maintenance.maintenanceStatus eq 'Completed'}">
                                                                    <a href="changeStatus.jsp?maintenanceID=${maintenance.maintenanceID}&vehicleID=${maintenance.vehicleID}&status=Pending" 
                                                                       class="btn btn-warning btn-sm"
                                                                       onclick="return confirm('Are you sure you want to mark this maintenance as Pending? This will set the vehicle status to Under Maintenance.');">
                                                                        <i class="fas fa-clock me-1"></i>Mark Pending
                                                                    </a>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <a href="changeStatus.jsp?maintenanceID=${maintenance.maintenanceID}&vehicleID=${maintenance.vehicleID}&status=Completed" 
                                                                       class="btn btn-success btn-sm"
                                                                       onclick="return confirm('Are you sure you want to mark this maintenance as Completed? This will set the vehicle status to Available for Rent.');">
                                                                        <i class="fas fa-check me-1"></i>Mark Completed
                                                                    </a>
                                                                </c:otherwise>
                                                            </c:choose>
                                                            <a href="deleteMaintenance?maintenanceID=${maintenance.maintenanceID}" 
                                                               class="btn btn-danger btn-sm"
                                                               onclick="return confirm('Are you sure you want to delete this record?');">
                                                                <i class="fas fa-trash-alt me-1"></i>Delete
                                                            </a>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Footer -->
                <jsp:include page="footer.jsp" />
            </div>
        </div>

        <!-- Add Maintenance Modal -->
        <div class="modal fade" id="addMaintenanceModal" tabindex="-1" aria-labelledby="addMaintenanceModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="addMaintenanceModalLabel">
                            <i class="fas fa-plus-circle me-2"></i>Add New Maintenance Record
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <form action="addMaintenance" method="post">
                        <div class="modal-body">
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label for="vehicleID" class="form-label">Vehicle</label>
                                    <select class="form-select" id="vehicleID" name="vehicleID" required>
                                        <option value="" disabled selected>Select Vehicle</option>
                                        <c:choose>
                                            <c:when test="${not empty vehicleList}">
                                                <c:forEach items="${vehicleList}" var="vehicle">
                                                    <option value="${vehicle.vehicleID}">${vehicle.brand} ${vehicle.model} (ID: ${vehicle.vehicleID})</option>
                                                </c:forEach>
                                            </c:when>
                                            <c:otherwise>
                                                <option value="" disabled>No vehicles available</option>
                                            </c:otherwise>
                                        </c:choose>
                                    </select>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label for="maintenanceDate" class="form-label">Maintenance Date</label>
                                    <input type="date" class="form-control" id="maintenanceDate" name="maintenanceDate" required>
                                </div>
                            </div>
                            <div class="mb-3">
                                <label for="maintenanceDescription" class="form-label">Description</label>
                                <textarea class="form-control" id="maintenanceDescription" name="maintenanceDescription" rows="4" required></textarea>
                            </div>
                            <div class="mb-3">
                                <label for="maintenanceCost" class="form-label">Cost (RM)</label>
                                <div class="input-group">
                                    <span class="input-group-text">RM</span>
                                    <input type="number" step="0.01" class="form-control" id="maintenanceCost" name="maintenanceCost" required>
                                </div>
                            </div>
                        </div>
                        <%-- Hidden value, admin id --%>
                        <%
                            Admin admin = (Admin) session.getAttribute("admin");
                        %>
                        <input type="hidden" name="adminID" value="<%= admin.getAdminID()%>">
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                <i class="fas fa-times me-2"></i>Cancel
                            </button>
                            <button type="submit" class="btn btn-primary" <c:if test="${empty vehicleList}">disabled</c:if>>
                                    <i class="fas fa-save me-2"></i>Save Record
                                </button>
                            </div>
                        </form>
                    </div>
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

            <!-- Custom JavaScript for Table Filtering -->
            <script>
                                                                   $(document).ready(function () {
                                                                       // Initial filter on page load if search parameter exists
                                                                       var searchTerm = "${param.search}";
                                                                       if (searchTerm) {
                                                                           filterTable(searchTerm);
                                                                       }

                                                                       // Live filtering on input change
                                                                       $('#globalSearch').on('keyup', function () {
                                                                           var value = $(this).val().toLowerCase();
                                                                           filterTable(value);
                                                                       });

                                                                       // Filter table function
                                                                       function filterTable(value) {
                                                                           $('#maintenanceTable tbody tr').filter(function () {
                                                                               $(this).toggle($(this).text().toLowerCase().indexOf(value) > -1);
                                                                           });
                                                                       }

                                                                       // Handle form submission to preserve search term
                                                                       $('#filterForm').on('submit', function (e) {
                                                                           var searchTerm = $('#globalSearch').val();
                                                                           if (searchTerm) {
                                                                               // No need to prevent default, let the form submit to refresh with search param
                                                                           }
                                                                       });
                                                                   });
        </script>
    </body>
</html>