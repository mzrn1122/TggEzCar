<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <jsp:include page="header.jsp" />
    <title>Modify Payment</title>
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
                                    <h6 class="m-0 font-weight-bold text-primary">Modify Payment</h6>
                                </div>
                                <div class="card-body">
                                    <%
                                    Connection conn = null;
                                    PreparedStatement psRetrieve = null, psUpdate = null;
                                    ResultSet rs = null;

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

                                        // Retrieve existing payment details
                                        String query = "SELECT bookingID, paymentType, amount, paymentStatus, paymentDate, proofOfPayment FROM payment WHERE paymentID = ? AND isDeleted = 0";
                                        psRetrieve = conn.prepareStatement(query);
                                        psRetrieve.setInt(1, Integer.parseInt(paymentID));
                                        rs = psRetrieve.executeQuery();

                                        if (rs.next()) {
                                    %>

                                    <form action="modifyPayment.jsp" method="post" class="needs-validation" novalidate>
                                        <input type="hidden" name="paymentID" value="<%= paymentID %>">
                                        
                                        <div class="row mb-3">
                                            <div class="col-md-6">
                                                <label class="form-label">Booking ID:</label>
                                                <input type="text" class="form-control" value="<%= rs.getInt("bookingID") %>" disabled>
                                            </div>
                                            <div class="col-md-6">
                                                <label class="form-label">Payment Date:</label>
                                                <input type="text" class="form-control" value="<%= rs.getTimestamp("paymentDate") != null ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(rs.getTimestamp("paymentDate")) : "N/A" %>" disabled>
                                            </div>
                                        </div>

                                        <div class="row mb-3">
                                            <div class="col-md-6">
                                                <label class="form-label">Payment Type:</label>
                                                <select name="paymentType" class="form-select" required>
                                                    <option value="Bank Transfer" <%= rs.getString("paymentType").equals("Bank Transfer") ? "selected" : "" %>>Bank Transfer</option>
                                                    <option value="Card" <%= rs.getString("paymentType").equals("Card") ? "selected" : "" %>>Card</option>
                                                    <option value="Cash" <%= rs.getString("paymentType").equals("Cash") ? "selected" : "" %>>Cash</option>
                                                </select>
                                            </div>
                                            <div class="col-md-6">
                                                <label class="form-label">Amount (RM):</label>
                                                <input type="number" name="amount" class="form-control" value="<%= rs.getDouble("amount") %>" step="0.01" required>
                                            </div>
                                        </div>

                                        <div class="row mb-3">
                                            <div class="col-md-6">
                                                <label class="form-label">Payment Status:</label>
                                                <select name="paymentStatus" class="form-select" required>
                                                    <option value="Pending" <%= rs.getString("paymentStatus").equals("Pending") ? "selected" : "" %>>Pending</option>
                                                    <option value="Completed" <%= rs.getString("paymentStatus").equals("Completed") ? "selected" : "" %>>Completed</option>
                                                    <option value="Failed" <%= rs.getString("paymentStatus").equals("Failed") ? "selected" : "" %>>Failed</option>
                                                </select>
                                            </div>
                                            <div class="col-md-6">
                                                <label class="form-label">Proof of Payment:</label>
                                                <div class="input-group">
                                                    <% if (rs.getString("proofOfPayment") != null && !rs.getString("proofOfPayment").isEmpty()) { %>
                                                        <a href="<%= rs.getString("proofOfPayment") %>" target="_blank" class="btn btn-info">
                                                            <i class="fas fa-file-invoice me-2"></i>View Receipt
                                                        </a>
                                                    <% } else { %>
                                                        <span class="form-control bg-light">
                                                            <i class="fas fa-times-circle me-2 text-muted"></i>No receipt uploaded
                                                        </span>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="row">
                                            <div class="col-12">
                                                <button type="submit" class="btn btn-primary">
                                                    <i class="fas fa-save me-2"></i>Update Payment
                                                </button>
                                                <a href="adminPayments.jsp" class="btn btn-secondary">
                                                    <i class="fas fa-times me-2"></i>Cancel
                                                </a>
                                            </div>
                                        </div>
                                    </form>

                                    <%
                                        } else {
                                    %>
                                            <div class="alert alert-danger" role="alert">
                                                <i class="fas fa-exclamation-circle me-2"></i>Payment record not found.
                                            </div>
                                    <%
                                        }

                                        // Process update if form is submitted
                                        if (request.getMethod().equalsIgnoreCase("POST")) {
                                            String updatedType = request.getParameter("paymentType");
                                            String updatedAmount = request.getParameter("amount");
                                            String updatedStatus = request.getParameter("paymentStatus");

                                            // Validate required fields
                                            if (updatedType == null || updatedType.trim().isEmpty() ||
                                                updatedAmount == null || updatedAmount.trim().isEmpty() ||
                                                updatedStatus == null || updatedStatus.trim().isEmpty()) {
                                    %>
                                                <div class="alert alert-danger" role="alert">
                                                    <i class="fas fa-exclamation-circle me-2"></i>All fields are required.
                                                </div>
                                    <%
                                            } else {
                                                try {
                                                    double amount = Double.parseDouble(updatedAmount);
                                                    if (amount <= 0) {
                                    %>
                                                        <div class="alert alert-danger" role="alert">
                                                            <i class="fas fa-exclamation-circle me-2"></i>Amount must be greater than 0.
                                                        </div>
                                    <%
                                                    } else {
                                                        String updateSQL = "UPDATE payment SET paymentType = ?, amount = ?, paymentStatus = ? WHERE paymentID = ?";
                                                        psUpdate = conn.prepareStatement(updateSQL);
                                                        psUpdate.setString(1, updatedType);
                                                        psUpdate.setDouble(2, amount);
                                                        psUpdate.setString(3, updatedStatus);
                                                        psUpdate.setInt(4, Integer.parseInt(paymentID));

                                                        int rowsUpdated = psUpdate.executeUpdate();
                                                        if (rowsUpdated > 0) {
                                    %>
                                                            <div class="alert alert-success" role="alert">
                                                                <i class="fas fa-check-circle me-2"></i>Payment updated successfully!
                                                            </div>
                                                            <a href="adminPayments.jsp" class="btn btn-primary">
                                                                <i class="fas fa-arrow-left me-2"></i>Back to Payments
                                                            </a>
                                    <%
                                                        } else {
                                    %>
                                                            <div class="alert alert-danger" role="alert">
                                                                <i class="fas fa-exclamation-circle me-2"></i>Failed to update payment.
                                                            </div>
                                    <%
                                                        }
                                                    }
                                                } catch (NumberFormatException e) {
                                    %>
                                                    <div class="alert alert-danger" role="alert">
                                                        <i class="fas fa-exclamation-circle me-2"></i>Invalid amount format. Please enter a valid number.
                                                    </div>
                                    <%
                                                }
                                            }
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
                                            if (rs != null) rs.close();
                                            if (psRetrieve != null) psRetrieve.close();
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

    <!-- Form Validation -->
    <script>
        (function () {
            'use strict'
            var forms = document.querySelectorAll('.needs-validation')
            Array.prototype.slice.call(forms).forEach(function (form) {
                form.addEventListener('submit', function (event) {
                    if (!form.checkValidity()) {
                        event.preventDefault()
                        event.stopPropagation()
                    }
                    form.classList.add('was-validated')
                }, false)
            })
        })()
    </script>
</body>
</html> 