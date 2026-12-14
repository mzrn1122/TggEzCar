<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <jsp:include page="header.jsp" />
    <title>Delete Payment</title>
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
                    <div class="row">
                        <div class="col-12">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3">
                                    <h6 class="m-0 font-weight-bold text-primary">Delete Payment</h6>
                                </div>
                                <div class="card-body">
                                    <%
                                    Connection conn = null;
                                    PreparedStatement psUpdate = null;

                                    // Retrieve paymentID from request
                                    String paymentID = request.getParameter("paymentID");

                                    if (paymentID == null || paymentID.trim().isEmpty()) {
                                    %>
                                        <div class="alert alert-danger" role="alert">
                                            <i class="fas fa-exclamation-circle me-2"></i>Invalid payment ID.
                                        </div>
                                    <%
                                        return;
                                    }

                                    try {
                                        conn = DBConnection.getConnection();

                                        // Update payment record to mark as deleted
                                        String updateSQL = "UPDATE payment SET isDeleted = 1 WHERE paymentID = ?";
                                        psUpdate = conn.prepareStatement(updateSQL);
                                        psUpdate.setInt(1, Integer.parseInt(paymentID));

                                        int rowsUpdated = psUpdate.executeUpdate();
                                        if (rowsUpdated > 0) {
                                    %>
                                            <div class="alert alert-success" role="alert">
                                                <i class="fas fa-check-circle me-2"></i>Payment record successfully marked as deleted!
                                            </div>
                                            <a href="adminPayments.jsp" class="btn btn-primary">
                                                <i class="fas fa-arrow-left me-2"></i>Back to Payments
                                            </a>
                                    <%
                                        } else {
                                    %>
                                            <div class="alert alert-danger" role="alert">
                                                <i class="fas fa-exclamation-circle me-2"></i>Failed to update payment record. Please check if the ID exists.
                                            </div>
                                    <%
                                        }
                                    } catch (Exception e) {
                                    %>
                                        <div class="alert alert-danger" role="alert">
                                            <i class="fas fa-exclamation-circle me-2"></i>System error: <%= e.getMessage() %>
                                        </div>
                                    <%
                                        e.printStackTrace();
                                    } finally {
                                        try {
                                            if (psUpdate != null) psUpdate.close();
                                            if (conn != null) conn.close();
                                        } catch (Exception ignore) {}
                                    }
                                    %>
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