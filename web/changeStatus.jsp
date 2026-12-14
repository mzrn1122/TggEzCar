<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.vehiclerental.db.DBConnection" %>
<%@ page import="javax.servlet.http.HttpServletRequest" %>
<%@ page import="javax.servlet.ServletException" %>
<%@ page import="java.util.logging.Level" %>
<%@ page import="java.util.logging.Logger" %>

<%
    // Initialize logger
    Logger logger = Logger.getLogger("changeStatus.jsp");
    
    String message = "";
    String messageType = "info"; // Default message type
    int maintenanceID = 0;
    int vehicleID = 0;
    String newStatus = "";
    String sourcePage = request.getParameter("sourcePage"); // Get the source page

    try {
        // Validate and parse parameters
        maintenanceID = Integer.parseInt(request.getParameter("maintenanceID"));
        vehicleID = Integer.parseInt(request.getParameter("vehicleID"));
        newStatus = request.getParameter("status");
        
        if (newStatus == null || (!newStatus.equals("Completed") && !newStatus.equals("Pending"))) {
            throw new IllegalArgumentException("Invalid status parameter");
        }
        
        logger.log(Level.INFO, "Processing status change for maintenanceID: {0} to status: {1}", 
                  new Object[]{maintenanceID, newStatus});

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);
            
            try {
                // Update vehicle availability based on new maintenance status
                String updateVehicleStatusSql = "UPDATE vehicles SET availability = ? WHERE vehicleID = ?";
                PreparedStatement psUpdateVehicle = conn.prepareStatement(updateVehicleStatusSql);
                psUpdateVehicle.setInt(1, newStatus.equals("Completed") ? 1 : 0); // 1 for Available, 0 for Under Maintenance
                psUpdateVehicle.setInt(2, vehicleID);
                int vehicleUpdated = psUpdateVehicle.executeUpdate();
                logger.log(Level.INFO, "Vehicle status update result: {0}", vehicleUpdated);

                // Update maintenance status
                String updateMaintenanceStatusSql = "UPDATE vehiclemaintenance SET maintenanceStatus = ? WHERE maintenanceID = ?";
                PreparedStatement psUpdateMaintenance = conn.prepareStatement(updateMaintenanceStatusSql);
                psUpdateMaintenance.setString(1, newStatus);
                psUpdateMaintenance.setInt(2, maintenanceID);
                int maintenanceUpdated = psUpdateMaintenance.executeUpdate();
                logger.log(Level.INFO, "Maintenance status update result: {0}", maintenanceUpdated);

                // Check if both updates were successful
                if (vehicleUpdated > 0 && maintenanceUpdated > 0) {
                    conn.commit();
                    message = "Status updated successfully. Vehicle is now " + 
                             (newStatus.equals("Completed") ? "Available for Rent" : "Under Maintenance") + 
                             " and maintenance is marked as " + newStatus;
                    messageType = "success";
                    logger.log(Level.INFO, "Successfully updated vehicle and maintenance status");
                } else {
                    conn.rollback();
                    message = "Failed to update records. Please try again.";
                    messageType = "danger";
                    logger.log(Level.WARNING, "Failed to update records - vehicleUpdated: {0}, maintenanceUpdated: {1}", 
                             new Object[]{vehicleUpdated, maintenanceUpdated});
                }
            } catch (SQLException e) {
                conn.rollback();
                logger.log(Level.SEVERE, "SQL Exception during status update", e);
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    } catch (NumberFormatException e) {
        message = "Invalid ID parameters provided.";
        messageType = "danger";
        logger.log(Level.WARNING, "Invalid ID parameters provided", e);
    } catch (IllegalArgumentException e) {
        message = "Invalid status parameter provided.";
        messageType = "danger";
        logger.log(Level.WARNING, "Invalid status parameter provided", e);
    } catch (SQLException e) {
        message = "Database error: " + e.getMessage();
        messageType = "danger";
        logger.log(Level.SEVERE, "Database error during status update", e);
    }
    
    // Store message in session for better persistence
    request.getSession().setAttribute("message", message);
    request.getSession().setAttribute("messageType", messageType);
    
    // Redirect back to the appropriate page
    if ("history".equals(sourcePage)) {
        response.sendRedirect("vehicleMaintenanceHistory.jsp?vehicleID=" + vehicleID);
    } else {
        response.sendRedirect("maintenance");
    }
%>
