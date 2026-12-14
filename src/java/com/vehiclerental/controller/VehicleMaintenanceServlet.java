package com.vehiclerental.controller;

import com.vehiclerental.db.DBConnection;
import com.vehiclerental.model.VehicleMaintenance;
import com.vehiclerental.model.Vehicles;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * @author Mazrini
 */
@WebServlet("/maintenance")
public class VehicleMaintenanceServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(VehicleMaintenanceServlet.class.getName());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<VehicleMaintenance> maintenanceList = new ArrayList<>();
        List<Vehicles> vehicleList = new ArrayList<>();
        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            // Fetch maintenance records
            String query = "SELECT * FROM vehiclemaintenance ORDER BY maintenanceDate DESC";
            PreparedStatement ps = conn.prepareStatement(query);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                VehicleMaintenance maintenance = new VehicleMaintenance(
                        rs.getInt("maintenanceID"),
                        rs.getInt("vehicleID"),
                        rs.getDate("maintenanceDate"),
                        rs.getString("maintenanceDescription"),
                        rs.getDouble("maintenanceCost"),
                        rs.getString("maintenanceStatus")
                );
                maintenanceList.add(maintenance);
                logger.log(Level.INFO, "Fetched maintenance record - ID: {0}, Status: {1}",
                        new Object[]{maintenance.getMaintenanceID(), maintenance.getMaintenanceStatus()});
            }

            // Fetch all vehicles
            String vehicleQuery = "SELECT * FROM vehicles";
            PreparedStatement vehiclePs = conn.prepareStatement(vehicleQuery);
            ResultSet vehicleRs = vehiclePs.executeQuery();

            while (vehicleRs.next()) {
                Vehicles vehicle = new Vehicles(
                        vehicleRs.getInt("vehicleID"),
                        vehicleRs.getString("model"),
                        vehicleRs.getString("brand"),
                        vehicleRs.getInt("manufacturingYear"),
                        vehicleRs.getBoolean("availability"),
                        vehicleRs.getString("category"),
                        vehicleRs.getInt("mileage"),
                        vehicleRs.getDouble("ratePerDay"),
                        vehicleRs.getString("registrationNo")
                );
                vehicleList.add(vehicle);
            }

            // Set attributes
            request.setAttribute("maintenanceList", maintenanceList);
            request.setAttribute("vehicleList", vehicleList);

            // Check response commitment
            if (!response.isCommitted()) {
                logger.log(Level.INFO, "Forwarding to maintenance.jsp");
                request.getRequestDispatcher("/maintenance.jsp").forward(request, response);
            } else {
                logger.log(Level.WARNING, "Response already committed, cannot forward to maintenance.jsp");
                throw new ServletException("Response already committed");
            }

        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching maintenance records", e);
            request.setAttribute("errorMessage", "Error fetching maintenance records: " + e.getMessage());
            if (!response.isCommitted()) {
                request.getRequestDispatcher("/maintenance.jsp").forward(request, response);
            } else {
                logger.log(Level.WARNING, "Response already committed in catch block");
                throw new ServletException("Response already committed");
            }
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    logger.log(Level.SEVERE, "Error closing database connection", e);
                }
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int maintenanceID = Integer.parseInt(request.getParameter("maintenanceID"));
        int vehicleID = Integer.parseInt(request.getParameter("vehicleID"));
        String message = "";

        try (Connection conn = DBConnection.getConnection()) {
            // Update vehicle availability to true (Available)
            String updateVehicleStatusSql = "UPDATE vehicles SET availability = ? WHERE vehicleID = ?";
            PreparedStatement psUpdateVehicle = conn.prepareStatement(updateVehicleStatusSql);
            psUpdateVehicle.setBoolean(1, true);
            psUpdateVehicle.setInt(2, vehicleID);
            int rowsUpdated = psUpdateVehicle.executeUpdate();

            if (rowsUpdated > 0) {
                // Update maintenance status to Completed
                String updateMaintenanceStatusSql = "UPDATE vehiclemaintenance SET maintenanceStatus = 'Completed' WHERE maintenanceID = ?";
                PreparedStatement psUpdateMaintenance = conn.prepareStatement(updateMaintenanceStatusSql);
                psUpdateMaintenance.setInt(1, maintenanceID);
                psUpdateMaintenance.executeUpdate();

                message = "Vehicle status updated to 'Available' and maintenance marked as 'Completed'.";
            } else {
                message = "Error: Could not update vehicle status.";
            }
        } catch (SQLException e) {
            message = "Error: " + e.getMessage();
            logger.log(Level.SEVERE, "Error updating maintenance status", e);
        }

        request.setAttribute("successMessage", message);
        if (!response.isCommitted()) {
            request.getRequestDispatcher("/maintenance").forward(request, response);
        } else {
            logger.log(Level.WARNING, "Response already committed in doPost");
            throw new ServletException("Response already committed");
        }
    }
}
