package com.vehiclerental.controller;

import com.vehiclerental.db.DBConnection;
import com.vehiclerental.model.Vehicles;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

/**
 * @author Mazrini
 */
@WebServlet("/vehicles")
public class VehicleServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Vehicles> vehicles = new ArrayList<>();
        String search = request.getParameter("search");
        String avail = request.getParameter("availablity");

        try (Connection conn = DBConnection.getConnection()) {
            StringBuilder sql = new StringBuilder("SELECT * FROM vehicles WHERE 1=1");

            if (search != null && !search.isEmpty()) {
                sql.append(" AND (brand LIKE ? OR model LIKE ? OR registrationNo LIKE ?)");
            }
            if (avail != null && !avail.isEmpty()) {
                sql.append(" AND availablity = ?");
            }

            PreparedStatement ps = conn.prepareStatement(sql.toString());
            int paramIndex = 1;

            if (search != null && !search.isEmpty()) {
                ps.setString(paramIndex++, "%" + search + "%");
                ps.setString(paramIndex++, "%" + search + "%");
                ps.setString(paramIndex++, "%" + search + "%");
            }
            if (avail != null && !avail.isEmpty()) {
                ps.setBoolean(paramIndex++, avail.equals("1"));
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Vehicles v = new Vehicles(
                        rs.getInt("vehicleID"),
                        rs.getString("model"),
                        rs.getString("brand"),
                        rs.getInt("manufacturingYear"),
                        rs.getBoolean("availablity"),
                        rs.getString("category"),
                        rs.getInt("mileage"),
                        rs.getDouble("ratePerDay"),
                        rs.getString("registrationNo")
                );
                vehicles.add(v);
            }

            request.setAttribute("vehicles", vehicles);
            request.getRequestDispatcher("vehicleManagement.jsp").forward(request, response);

        } catch (SQLException e) {
        }
    }
}
