<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.time.LocalDateTime" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="header.jsp" />
        <title>Payment Management</title>
        <style>
            .filter-buttons {
                margin-bottom: 1.5rem;
                display: flex;
                align-items: center;
                flex-wrap: wrap;
                gap: 0.5rem;
            }

            .filter-buttons button {
                padding: 0.5rem 1rem;
                border: 1px solid #ccc;
                border-radius: 4px;
                cursor: pointer;
                background-color: #f8f9fa;
                color: #333;
                transition: all 0.2s ease;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }

            .filter-buttons button .count {
                background-color: rgba(0, 0, 0, 0.1);
                padding: 0.1rem 0.4rem;
                border-radius: 10px;
                font-size: 0.8rem;
            }

            .filter-buttons button.active {
                background-color: #007bff;
                color: white;
                border-color: #007bff;
            }

            .filter-buttons button.active .count {
                background-color: rgba(255, 255, 255, 0.2);
            }

            .pending-filter-container {
                display: none;
                margin-left: 0.5rem;
                position: relative;
            }

            .pending-filter-container.active {
                display: inline-block;
            }

            .pending-filter-container select {
                padding: 0.5rem 2.5rem 0.5rem 1rem;
                border: 1px solid #007bff;
                border-radius: 4px;
                background-color: #fff;
                color: #333;
                cursor: pointer;
                appearance: none;
                background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%23007bff' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
                background-repeat: no-repeat;
                background-position: right 0.5rem center;
                background-size: 1em;
                transition: all 0.2s ease;
                font-size: 0.9rem;
                min-width: 150px;
            }

            .pending-filter-container select:hover {
                border-color: #0056b3;
                box-shadow: 0 0 0 2px rgba(0, 123, 255, 0.25);
            }

            .pending-filter-container select:focus {
                outline: none;
                border-color: #0056b3;
                box-shadow: 0 0 0 3px rgba(0, 123, 255, 0.25);
            }

            .pending-filter-container::after {
                content: '';
                position: absolute;
                right: 0.5rem;
                top: 50%;
                transform: translateY(-50%);
                width: 0;
                height: 0;
                border-left: 5px solid transparent;
                border-right: 5px solid transparent;
                border-top: 5px solid #007bff;
                pointer-events: none;
            }

            .status-badge {
                display: inline-block;
                padding: 0.3rem 0.6rem;
                border-radius: 20px;
                font-size: 0.75rem;
                font-weight: 600;
            }

            .status-Pending {
                background-color: #fff3cd;
                color: #85640a;
            }

            .status-Confirmed {
                background-color: #d1ecf1;
                color: #0c5460;
            }

            .status-Failed {
                background-color: #f8d7da;
                color: #721c24;
            }

            .status-Completed {
                background-color: #d4edda;
                color: #155724;
            }

            .status-Cancelled {
                background-color: #f8d7da;
                color: #721c24;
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
                        <div class="row mb-4">
                            <div class="col-12">
                                <h2 class="mb-4">Payments Management</h2>
                            </div>
                        </div>

                        <!-- Search and Filter Form -->
                        <div class="row mb-4">
                            <div class="col-md-4">
                                <div class="input-group">
                                    <span class="input-group-text"><i class="fas fa-search"></i></span>
                                    <input type="text" id="searchInput" class="form-control" placeholder="Search payments...">
                                </div>
                            </div>
                        </div>

                        <div class="filter-buttons">
                            <button class="filter-btn active" data-status="Pending">Pending <span class="count" id="pendingCount">0</span></button>
                            <div id="pendingFilterContainer" class="pending-filter-container">
                                <select id="pendingFilter" class="form-select">
                                    <option value="All">All Pending</option>
                                    <option value="Bank Transfer">Bank Transfer</option>
                                    <option value="Cash">Cash</option>
                                </select>
                            </div>
                            <button class="filter-btn" data-status="Confirmed">Confirmed <span class="count" id="confirmedCount">0</span></button>
                            <button class="filter-btn" data-status="Failed">Failed <span class="count" id="failedCount">0</span></button>
                            <button class="filter-btn" data-status="Completed">Completed <span class="count" id="completedCount">0</span></button>
                            <button class="filter-btn" data-status="Cancelled">Cancelled <span class="count" id="cancelledCount">0</span></button>
                            <button class="filter-btn" data-status="all">All <span class="count" id="allCount">0</span></button>
                        </div>

                        <div class="card shadow mb-4">
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-bordered table-hover">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Booking ID</th>
                                                <th>Payment Type</th>
                                                <th>Amount</th>
                                                <th>Payment Status</th>
                                                <th>Payment Date</th>
                                                <th>Receipt</th>
                                                <th>Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <%
                                                Connection conn = null;
                                                PreparedStatement psPayments = null;
                                                ResultSet rs = null;
                                                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
                                                String currentDateTime = sdf.format(new Date());

                                                try {
                                                    conn = DBConnection.getConnection();

                                                    // Retrieve all payments from the `payment` table
                                                    String query = "SELECT paymentID, bookingID, paymentType, amount, paymentStatus, paymentDate, proofOfPayment FROM payment WHERE isDeleted = 0";

                                                    // Add filter condition if payment type is selected
                                                    if (request.getParameter("paymentType") != null && !request.getParameter("paymentType").isEmpty()) {
                                                        query += " AND paymentType = ?";
                                                    }

                                                    query += " ORDER BY paymentDate DESC";
                                                    psPayments = conn.prepareStatement(query);

                                                    // Set parameter if payment type filter is applied
                                                    if (request.getParameter("paymentType") != null && !request.getParameter("paymentType").isEmpty()) {
                                                        psPayments.setString(1, request.getParameter("paymentType"));
                                                    }

                                                    rs = psPayments.executeQuery();

                                                    while (rs.next()) {
                                                        String paymentStatus = rs.getString("paymentStatus");
                                                        String receiptLink = rs.getString("proofOfPayment") != null
                                                                ? "<a href='" + rs.getString("proofOfPayment") + "' target='_blank' class='btn btn-info btn-sm' title='View Receipt'><i class='fas fa-file-invoice'></i></a>"
                                                                : "<span class='text-muted'>No Receipt</span>";
                                            %>
                                            <tr class="payment-row" data-status="<%= paymentStatus%>" data-type="<%= rs.getString("paymentType")%>">
                                                <td><%= rs.getInt("bookingID")%></td>
                                                <td><%= rs.getString("paymentType") != null ? rs.getString("paymentType") : "N/A"%></td>
                                                <td>RM<%= String.format("%.2f", rs.getDouble("amount"))%></td>
                                                <td>
                                                    <span class="status-badge status-<%= paymentStatus%>">
                                                        <%= paymentStatus%>
                                                    </span>
                                                </td>
                                                <td><%= rs.getTimestamp("paymentDate") != null ? sdf.format(rs.getTimestamp("paymentDate")) : "N/A"%></td>
                                                <td><%= receiptLink%></td>
                                                <td>
                                                    <div class="btn-group" role="group">
                                                        <% if ("Pending".equals(paymentStatus)) {%>
                                                        <form action="${pageContext.request.contextPath}/UpdatePaymentStatus" method="post" class="d-inline-block">
                                                            <input type="hidden" name="paymentId" value="<%= rs.getInt("paymentID")%>">
                                                            <input type="hidden" name="paymentStatus" value="Confirmed">
                                                            <button type="submit" class="btn btn-success btn-sm" title="Verify Payment" onclick="return confirm('Are you sure you want to verify payment <%= rs.getInt("paymentID")%>?')">
                                                                <i class="fas fa-check"></i>
                                                            </button>
                                                        </form>
                                                        <form action="${pageContext.request.contextPath}/UpdatePaymentStatus" method="post" class="d-inline-block">
                                                            <input type="hidden" name="paymentId" value="<%= rs.getInt("paymentID")%>">
                                                            <input type="hidden" name="paymentStatus" value="Failed">
                                                            <button type="submit" class="btn btn-danger btn-sm" title="Reject Payment" onclick="return confirm('Are you sure you want to reject payment <%= rs.getInt("paymentID")%>?')">
                                                                <i class="fas fa-times"></i>
                                                            </button>
                                                        </form>
                                                        <% } else if ("Confirmed".equals(paymentStatus)) {%>
                                                        <form action="${pageContext.request.contextPath}/UpdatePaymentStatus" method="post" class="d-inline-block">
                                                            <input type="hidden" name="paymentId" value="<%= rs.getInt("paymentID")%>">
                                                            <input type="hidden" name="paymentStatus" value="Completed">
                                                            <button type="submit" class="btn btn-success btn-sm" title="Complete Payment" onclick="return confirm('Are you sure you want to mark payment <%= rs.getInt("paymentID")%> as completed?')">
                                                                <i class="fas fa-check-double"></i>
                                                            </button>
                                                        </form>
                                                        <% }%>
                                                        <form action="deletePayment.jsp" method="post" class="d-inline-block">
                                                            <input type="hidden" name="paymentID" value="<%= rs.getInt("paymentID")%>">
                                                            <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Are you sure you want to delete this payment?');" title="Delete Payment">
                                                                <i class="fas fa-trash"></i>
                                                            </button>
                                                        </form>
                                                    </div>
                                                </td>
                                            </tr>
                                            <%
                                                    }
                                                } catch (Exception e) {
                                                    out.println("<div class='alert alert-danger' role='alert'><strong>Error:</strong> " + e.getMessage() + "</div>");
                                                    e.printStackTrace();
                                                } finally {
                                                    try {
                                                        if (rs != null) {
                                                            rs.close();
                                                        }
                                                        if (psPayments != null) {
                                                            psPayments.close();
                                                        }
                                                        if (conn != null) {
                                                            conn.close();
                                                        }
                                                    } catch (Exception ignore) {
                                                    }
                                                }
                                            %>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <div class="timestamp">Last updated: <%= currentDateTime%></div>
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
                                                                        const filterButtons = document.querySelectorAll('.filter-btn');
                                                                        const paymentRows = document.querySelectorAll('.payment-row');
                                                                        const searchInput = document.getElementById('searchInput');
                                                                        const pendingFilter = document.getElementById('pendingFilter');
                                                                        const statusCounts = {
                                                                            'Pending': document.getElementById('pendingCount'),
                                                                            'Confirmed': document.getElementById('confirmedCount'),
                                                                            'Failed': document.getElementById('failedCount'),
                                                                            'Completed': document.getElementById('completedCount'),
                                                                            'Cancelled': document.getElementById('cancelledCount'),
                                                                            'all': document.getElementById('allCount')
                                                                        };

                                                                        function updateStatusCounts() {
                                                                            const counts = {
                                                                                'Pending': 0,
                                                                                'Confirmed': 0,
                                                                                'Failed': 0,
                                                                                'Completed': 0,
                                                                                'Cancelled': 0
                                                                            };

                                                                            paymentRows.forEach(row => {
                                                                                const status = row.getAttribute('data-status');
                                                                                if (status && counts.hasOwnProperty(status)) {
                                                                                    counts[status]++;
                                                                                }
                                                                            });

                                                                            // Update all counts
                                                                            Object.keys(counts).forEach(status => {
                                                                                if (statusCounts[status]) {
                                                                                    statusCounts[status].textContent = counts[status];
                                                                                }
                                                                            });

                                                                            // Update total count
                                                                            statusCounts['all'].textContent = paymentRows.length;
                                                                        }

                                                                        function filterRows(status, type = 'All') {
                                                                            paymentRows.forEach(row => {
                                                                                const rowStatus = row.getAttribute('data-status');
                                                                                const rowType = row.getAttribute('data-type');
                                                                                if (status === 'all' ||
                                                                                        (rowStatus === status && (type === 'All' || rowType === type))) {
                                                                                    row.classList.remove('hidden');
                                                                                } else {
                                                                                    row.classList.add('hidden');
                                                                                }
                                                                            });
                                                                        }

                                                                        function searchRows(searchText) {
                                                                            paymentRows.forEach(row => {
                                                                                const text = row.textContent.toLowerCase();
                                                                                if (text.includes(searchText.toLowerCase())) {
                                                                                    row.classList.remove('hidden');
                                                                                } else {
                                                                                    row.classList.add('hidden');
                                                                                }
                                                                            });
                                                                        }

                                                                        filterButtons.forEach(button => {
                                                                            button.addEventListener('click', function () {
                                                                                const status = this.getAttribute('data-status');
                                                                                filterButtons.forEach(btn => btn.classList.remove('active'));
                                                                                this.classList.add('active');
                                                                                if (status === 'Pending') {
                                                                                    document.getElementById('pendingFilterContainer').classList.add('active');
                                                                                    filterRows(status, pendingFilter.value);
                                                                                } else {
                                                                                    document.getElementById('pendingFilterContainer').classList.remove('active');
                                                                                    filterRows(status);
                                                                                }
                                                                            });
                                                                        });

                                                                        pendingFilter.addEventListener('change', function () {
                                                                            filterRows('Pending', this.value);
                                                                        });

                                                                        searchInput.addEventListener('input', function () {
                                                                            const searchText = this.value;
                                                                            searchRows(searchText);
                                                                        });

                                                                        // Initial filter and count update
                                                                        filterRows('Pending');
                                                                        updateStatusCounts();
                                                                    });
        </script>
    </body>
</html>