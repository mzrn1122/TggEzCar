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
@WebServlet("/deleteVehicle")
public class DeleteVehicleServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int vehicleID = Integer.parseInt(request.getParameter("vehicleID"));
        boolean canDelete = true;

        try (Connection conn = DBConnection.getConnection()) {

            if (canDelete) {
                String sql = "UPDATE `vehicles` SET `isDeleted`= 1 WHERE `vehicleID` = ?";
                PreparedStatement psDelete = conn.prepareStatement(sql);
                psDelete.setInt(1, vehicleID);
                psDelete.executeUpdate();
                response.sendRedirect("vehicleManagement.jsp");
            } else {
                response.setContentType("text/html");
                response.getWriter().println("<script>alert('Cannot delete vehicle: it is referenced in booking or maintenance records.');window.location='vehicleManagement.jsp';</script>");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().println("Database error: " + e.getMessage());
        }
    }
}
