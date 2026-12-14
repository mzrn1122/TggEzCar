package com.vehiclerental.controller;

import com.vehiclerental.db.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

/**
 * @author Mazrini
 */
@WebServlet("/deleteMaintenance")
public class DeleteMaintenanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String idStr = request.getParameter("maintenanceID");
        if (idStr == null || idStr.trim().isEmpty()) {
            // No ID provided, redirect back with error message or just redirect
            response.sendRedirect("maintenance");
            return;
        }

        int maintenanceID = Integer.parseInt(idStr);

        Connection conn = DBConnection.getConnection();

        try {
            String sql = "DELETE FROM vehiclemaintenance WHERE maintenanceID = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, maintenanceID);

            int rowsDeleted = ps.executeUpdate();

            HttpSession session = request.getSession();
            if (rowsDeleted > 0) {
                session.setAttribute("successMessage", "Maintenance record deleted successfully.");
            } else {
                session.setAttribute("errorMessage", "Maintenance record not found or could not be deleted.");
            }

            response.sendRedirect("maintenance");

        } catch (SQLException e) {
            e.printStackTrace();
            HttpSession session = request.getSession();
            session.setAttribute("errorMessage", "Database error occurred during deletion.");
            response.sendRedirect("maintenance");
        }
    }
}
