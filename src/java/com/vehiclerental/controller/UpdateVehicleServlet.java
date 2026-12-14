/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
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
@WebServlet("/UpdateVehicleServlet")
public class UpdateVehicleServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int vehicleID = Integer.parseInt(request.getParameter("vehicleID"));
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        int year = Integer.parseInt(request.getParameter("manufacturingYear"));
        boolean availability = request.getParameter("availability").equals("1");
        String category = request.getParameter("category");
        int mileage = Integer.parseInt(request.getParameter("mileage"));
        double ratePerDay = Double.parseDouble(request.getParameter("ratePerDay"));
        String registrationNo = request.getParameter("registrationNo");

        try (Connection conn = DBConnection.getConnection()) {
            String sql = "UPDATE vehicles SET brand=?, model=?, manufacturingYear=?, availability=?, category=?, mileage=?, ratePerDay=?, registrationNo=? WHERE vehicleID=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, brand);
            ps.setString(2, model);
            ps.setInt(3, year);
            ps.setBoolean(4, availability);
            ps.setString(5, category);
            ps.setInt(6, mileage);
            ps.setDouble(7, ratePerDay);
            ps.setString(8, registrationNo);
            ps.setInt(9, vehicleID);

            ps.executeUpdate();
            response.sendRedirect("vehicles");
        } catch (SQLException e) {
        }
    }
}
