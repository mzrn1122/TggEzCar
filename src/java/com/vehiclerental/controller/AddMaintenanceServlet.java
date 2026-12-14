package com.vehiclerental.controller;

import com.vehiclerental.db.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

/**
 * @author Mazrini
 */
@WebServlet("/addMaintenance")
public class AddMaintenanceServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Connection conn = null;
        try {
            // Read form parameters with exact names from JSP
            int vehicleID = Integer.parseInt(request.getParameter("vehicleID"));
            String dateStr = request.getParameter("maintenanceDate");
            String maintenanceDescription = request.getParameter("maintenanceDescription");
            double maintenanceCost = Double.parseDouble(request.getParameter("maintenanceCost"));
            String adminID = request.getParameter("adminID");

            // Parse date carefully
            Date maintenanceDate = null;
            try {
                maintenanceDate = Date.valueOf(dateStr); // expects yyyy-MM-dd format
            } catch (IllegalArgumentException e) {
                request.setAttribute("errorMessage", "Invalid date format.");
                request.getRequestDispatcher("maintenance.jsp").forward(request, response);
                return;
            }

            // DB connection
            conn = DBConnection.getConnection();

            // Use your DB column names consistently here!
            String sql = "INSERT INTO vehiclemaintenance (vehicleID, maintenanceDate, maintenanceDescription, maintenanceCost, maintenanceStatus, createdBy) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, vehicleID);
            ps.setDate(2, maintenanceDate);
            ps.setString(3, maintenanceDescription);
            ps.setDouble(4, maintenanceCost);
            ps.setString(5, "Pending"); // Set initial status as Pending
            ps.setString(6, adminID); //

            int rowsAffected = ps.executeUpdate();

            if (rowsAffected > 0) {
                // Update vehicle availability to Under Maintenance
                String updateVehicleSql = "UPDATE vehicles SET availability = 2 WHERE vehicleID = ?";
                PreparedStatement updatePs = conn.prepareStatement(updateVehicleSql);
                updatePs.setInt(1, vehicleID);
                updatePs.executeUpdate();

                request.getSession().setAttribute("successMessage", "Maintenance record added successfully.");
            } else {
                request.getSession().setAttribute("errorMessage", "Failed to add maintenance record.");
            }

            response.sendRedirect("maintenance");

        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("errorMessage", "Database error: " + e.getMessage());
            response.sendRedirect("maintenance");
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("errorMessage", "Invalid input format.");
            response.sendRedirect("maintenance");
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
