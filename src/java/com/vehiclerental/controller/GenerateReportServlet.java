package com.vehiclerental.controller;

import com.vehiclerental.model.Report;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet for handling report generation requests.
 *
 * @author Naim Najmi
 */
public class GenerateReportServlet extends HttpServlet {

    // Initialize logger for the servlet
    private static final Logger LOGGER = Logger.getLogger(GenerateReportServlet.class.getName());
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    /**
     * Processes requests for both HTTP GET and POST methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Log incoming request details
        LOGGER.log(Level.INFO, "Processing request: Method={0}, URI={1}",
                new Object[]{request.getMethod(), request.getRequestURI()});

        // Extract form parameters
        String reportCategory = request.getParameter("reportCategory");
        String reportType = request.getParameter("reportType");
        String dateRangeType = request.getParameter("dateRangeType");
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String role = request.getParameter("role");
        String bookingStatus = request.getParameter("bookingStatus");
        String vehicleId = request.getParameter("vehicleId");
        String category = request.getParameter("category");
        String availability = request.getParameter("availability");
        String paymentType = request.getParameter("paymentType");
        String paymentStatus = request.getParameter("paymentStatus");
        String maintenanceStatus = request.getParameter("maintenanceStatus");

        // Log form parameters
        LOGGER.log(Level.INFO, "Form Parameters: reportCategory={0}, reportType={1}, dateRangeType={2}, startDate={3}, endDate={4}, role={5}, bookingStatus={6}, vehicleId={7}, category={8}, availability={9}, paymentType={10}, paymentStatus={11}, maintenanceStatus={12}",
                new Object[]{reportCategory, reportType, dateRangeType, startDate, endDate, role, bookingStatus, vehicleId, category, availability, paymentType, paymentStatus, maintenanceStatus});

        // Validate report category and type
        if (reportCategory == null || reportType == null) {
            LOGGER.log(Level.WARNING, "Missing report category or type: reportCategory={0}, reportType={1}",
                    new Object[]{reportCategory, reportType});
            request.setAttribute("message", "Report category and type are required.");
            request.setAttribute("messageClass", "alert-danger");
            request.getRequestDispatcher("reports.jsp").forward(request, response);
            return;
        }

        // Validate dates if custom date range is selected
        if ("custom".equals(dateRangeType)) {
            if (startDate == null || startDate.trim().isEmpty() || endDate == null || endDate.trim().isEmpty()) {
                LOGGER.log(Level.WARNING, "Missing dates for custom range: startDate={0}, endDate={1}",
                        new Object[]{startDate, endDate});
                request.setAttribute("message", "Both start date and end date are required for custom date range.");
                request.setAttribute("messageClass", "alert-danger");
                request.getRequestDispatcher("reports.jsp").forward(request, response);
                return;
            }

            try {
                // Validate date format
                LocalDate start = LocalDate.parse(startDate, DATE_FORMATTER);
                LocalDate end = LocalDate.parse(endDate, DATE_FORMATTER);
                
                // Validate date range
                if (end.isBefore(start)) {
                    LOGGER.log(Level.WARNING, "Invalid date range: startDate={0}, endDate={1}",
                            new Object[]{startDate, endDate});
                    request.setAttribute("message", "End date cannot be before start date.");
                    request.setAttribute("messageClass", "alert-danger");
                    request.getRequestDispatcher("reports.jsp").forward(request, response);
                    return;
                }
            } catch (DateTimeParseException e) {
                LOGGER.log(Level.WARNING, "Invalid date format: {0}", e.getMessage());
                request.setAttribute("message", "Invalid date format. Please use YYYY-MM-DD format.");
                request.setAttribute("messageClass", "alert-danger");
                request.getRequestDispatcher("reports.jsp").forward(request, response);
                return;
            }
        }

        try {
            // Delegate report generation to Report class
            Report report = new Report();
            Report.ReportResult reportResult = report.generateReport(
                    reportCategory, reportType, dateRangeType, startDate, endDate,
                    role, bookingStatus, vehicleId, category, availability,
                    paymentType, paymentStatus, maintenanceStatus);

            // Set attributes and forward to JSP for rendering
            request.setAttribute("reportTitle", reportResult.getReportTitle());
            request.setAttribute("headers", reportResult.getHeaders());
            request.setAttribute("results", reportResult.getResults());
            request.setAttribute("summaryStats", reportResult.getSummaryStats());
            request.setAttribute("conclusions", reportResult.getConclusions());
            request.setAttribute("reportResult", reportResult);
            
            // Log the summary stats and conclusions
            LOGGER.log(Level.INFO, "Summary Stats: {0}", reportResult.getSummaryStats());
            LOGGER.log(Level.INFO, "Conclusions: {0}", reportResult.getConclusions());
            LOGGER.log(Level.INFO, "Forwarding to reportResults.jsp with attributes set");
            request.getRequestDispatcher("reportResults.jsp").forward(request, response);

        } catch (SQLException | ClassNotFoundException e) {
            LOGGER.log(Level.SEVERE, "Error generating report: {0}", e.getMessage());
            request.setAttribute("message", "Error generating report: " + e.getMessage());
            request.setAttribute("messageClass", "alert-danger");
            request.getRequestDispatcher("reports.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Servlet for generating reports";
    }
}
