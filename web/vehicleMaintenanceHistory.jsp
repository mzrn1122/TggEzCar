<%-- 
    Document   : vehicleMaintenanceHistory
    Created on : 11 May 2025, 5:02:07 pm
    Author     : user
--%>

<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%
    // Get vehicleID from request parameter
    String vehicleIDStr = request.getParameter("vehicleID");
    int vehicleID = 0;
    String brand = "", model = "", registrationNo = "";
    String vehicleImagePath = "";
    List<Map<String, Object>> maintenanceList = new ArrayList<>();
    double totalCost = 0.0;
    java.sql.Date lastMaintenanceDate = null;
    
    if (vehicleIDStr != null && !vehicleIDStr.trim().isEmpty()) {
        try {
            vehicleID = Integer.parseInt(vehicleIDStr.trim());
            
            // Fetch vehicle details and maintenance records
            try (Connection conn = DBConnection.getConnection()) {
                // Fetch vehicle details
                String vehicleSql = "SELECT v.brand, v.model, v.registrationNo, v.vehicleImagePath, " +
                                  "COUNT(m.maintenanceID) as maintenanceCount " +
                                  "FROM vehicles v " +
                                  "LEFT JOIN vehiclemaintenance m ON v.vehicleID = m.vehicleID " +
                                  "WHERE v.vehicleID = ? " +
                                  "GROUP BY v.vehicleID, v.brand, v.model, v.registrationNo, v.vehicleImagePath";
                PreparedStatement vehiclePs = conn.prepareStatement(vehicleSql);
                vehiclePs.setInt(1, vehicleID);
                ResultSet vehicleRs = vehiclePs.executeQuery();
                
                if (vehicleRs.next()) {
                    brand = vehicleRs.getString("brand");
                    model = vehicleRs.getString("model");
                    registrationNo = vehicleRs.getString("registrationNo");
                    vehicleImagePath = vehicleRs.getString("vehicleImagePath");
                    
                    // Set vehicle details in request scope
                    request.setAttribute("brand", brand);
                    request.setAttribute("model", model);
                    request.setAttribute("registrationNo", registrationNo);
                    request.setAttribute("vehicleID", vehicleID);
                    request.setAttribute("vehicleImagePath", vehicleImagePath);
                }
                
                // Fetch maintenance records
                String maintenanceSql = "SELECT * FROM vehiclemaintenance WHERE vehicleID = ? ORDER BY maintenanceDate DESC";
                PreparedStatement maintenancePs = conn.prepareStatement(maintenanceSql);
                maintenancePs.setInt(1, vehicleID);
                ResultSet maintenanceRs = maintenancePs.executeQuery();
                
                while (maintenanceRs.next()) {
                    Map<String, Object> maintenance = new HashMap<>();
                    maintenance.put("maintenanceID", maintenanceRs.getInt("maintenanceID"));
                    maintenance.put("vehicleID", maintenanceRs.getInt("vehicleID")); // Add vehicleID to the map
                    maintenance.put("maintenanceDate", maintenanceRs.getDate("maintenanceDate"));
                    maintenance.put("maintenanceDescription", maintenanceRs.getString("maintenanceDescription"));
                    maintenance.put("maintenanceCost", maintenanceRs.getDouble("maintenanceCost"));
                    maintenance.put("maintenanceStatus", maintenanceRs.getString("maintenanceStatus"));
                    maintenanceList.add(maintenance);
                    
                    // Calculate total cost
                    totalCost += maintenanceRs.getDouble("maintenanceCost");
                    
                    // Get last maintenance date
                    if (lastMaintenanceDate == null) {
                        lastMaintenanceDate = maintenanceRs.getDate("maintenanceDate");
                    }
                }
                
                // Set attributes in request scope
                request.setAttribute("maintenanceList", maintenanceList);
                request.setAttribute("totalCost", totalCost);
                request.setAttribute("lastMaintenanceDate", lastMaintenanceDate);
                
            } catch (SQLException e) {
                e.printStackTrace();
                request.setAttribute("errorMessage", "Database error occurred while fetching vehicle details.");
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Invalid vehicle ID format.");
        }
    } else {
        request.setAttribute("errorMessage", "Vehicle ID is required.");
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
        <jsp:include page="header.jsp" />
        <title>TggEzCar Rental - Vehicle Maintenance History</title>
        <style>
            .vehicle-image-container {
                text-align: center;
                margin-bottom: 1.5rem;
            }
            .vehicle-image {
                width: 300px;
                height: 200px;
                object-fit: cover;
                border-radius: 8px;
                border: 2px solid #ddd;
                margin-bottom: 1rem;
            }
            .message {
                font-size: 1rem;
                margin-bottom: 1rem;
                text-align: center;
            }
            .maintenance-summary {
                background-color: #f8f9fa;
                border-radius: 8px;
                padding: 1rem;
                margin-bottom: 1rem;
            }
            .maintenance-summary-item {
                display: flex;
                justify-content: space-between;
                margin-bottom: 0.5rem;
            }
            .maintenance-summary-item:last-child {
                margin-bottom: 0;
            }
        </style>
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
                                <h2>Vehicle Maintenance History</h2>
                                <nav aria-label="breadcrumb">
                                    <ol class="breadcrumb">
                                        <li class="breadcrumb-item"><a href="vehicleManagement.jsp">Vehicle Management</a></li>
                                        <li class="breadcrumb-item active">Maintenance History</li>
                                    </ol>
                                </nav>
                            </div>
                        </div>

                        <!-- Alert Messages -->
                        <c:if test="${not empty sessionScope.message}">
                            <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show" role="alert">
                                <i class="fas ${sessionScope.messageType eq 'success' ? 'fa-check-circle' : 'fa-exclamation-circle'} me-2"></i>
                                ${sessionScope.message}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                            <c:remove var="message" scope="session" />
                            <c:remove var="messageType" scope="session" />
                        </c:if>

                        <!-- Vehicle Details Card -->
                        <div class="card mb-4">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fas fa-car me-2"></i>Vehicle Details</h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-4">
                                        <div class="vehicle-image-container">
                                            <img src="${pageContext.request.contextPath}/${not empty vehicleImagePath ? vehicleImagePath : 'images/vehicles/default_vehicle.jpg'}" 
                                                 alt="Vehicle Image" 
                                                 class="img-fluid rounded"
                                                 style="max-width: 100%; height: auto; border: 1px solid #ddd;">
                                        </div>
                                    </div>
                                    <div class="col-md-8">
                                        <div class="row">
                                            <div class="col-md-6">
                                                <p><strong>Brand:</strong> ${brand}</p>
                                                <p><strong>Model:</strong> ${model}</p>
                                            </div>
                                            <div class="col-md-6">
                                                <p><strong>Registration No:</strong> ${registrationNo}</p>
                                                <p><strong>Vehicle ID:</strong> ${vehicleID}</p>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Maintenance Summary Card -->
                        <div class="card mb-4">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fas fa-chart-bar me-2"></i>Maintenance Summary</h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-4">
                                        <div class="card bg-light">
                                            <div class="card-body text-center">
                                                <h6 class="card-title">Total Maintenance Records</h6>
                                                <h3 class="mb-0">${maintenanceList.size()}</h3>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="card bg-light">
                                            <div class="card-body text-center">
                                                <h6 class="card-title">Total Maintenance Cost</h6>
                                                <h3 class="mb-0">RM <fmt:formatNumber value="${totalCost}" pattern="#,##0.00"/></h3>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="card bg-light">
                                            <div class="card-body text-center">
                                                <h6 class="card-title">Last Maintenance Date</h6>
                                                <h3 class="mb-0"><fmt:formatDate value="${lastMaintenanceDate}" pattern="dd/MM/yyyy"/></h3>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Maintenance Records Card -->
                        <div class="card mb-4">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fas fa-tools me-2"></i>Maintenance Records</h5>
                            </div>
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-hover">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Maintenance ID</th>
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
                                                    <td><fmt:formatDate value="${maintenance.maintenanceDate}" pattern="dd/MM/yyyy"/></td>
                                                    <td>${maintenance.maintenanceDescription}</td>
                                                    <td>RM <fmt:formatNumber value="${maintenance.maintenanceCost}" pattern="#,##0.00"/></td>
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
                                                                    <a href="changeStatus.jsp?maintenanceID=${maintenance.maintenanceID}&vehicleID=${vehicleID}&status=Pending&sourcePage=history" 
                                                                       class="btn btn-warning btn-sm"
                                                                       onclick="return confirm('Are you sure you want to mark this maintenance as Pending? This will set the vehicle status to Under Maintenance.');">
                                                                        <i class="fas fa-clock me-1"></i>Mark Pending
                                                                    </a>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <a href="changeStatus.jsp?maintenanceID=${maintenance.maintenanceID}&vehicleID=${vehicleID}&status=Completed&sourcePage=history" 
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
</body>
</html>     
</html>     