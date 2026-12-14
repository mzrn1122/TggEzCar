/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.vehiclerental.db;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 *
 * @author Naim Najmi
 */
public class DashboardDao {

    private static final Logger logger = Logger.getLogger(UIAccessObject.class.getName());

    public int getTotalBookings() throws SQLException {
        String query = "SELECT COUNT(*) FROM booking";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(query); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching total bookings", e);
            throw e;
        }
        return 0;
    }

    public int getBookingsByStatus(String status) throws SQLException {
        String query = "SELECT COUNT(*) FROM booking WHERE bookingStatus = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching bookings by status: " + status, e);
            throw e;
        }
        return 0;
    }

    public double getTotalRevenue() throws SQLException {
        String query = "SELECT SUM(amount) FROM payment WHERE paymentStatus = 'Completed'";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(query); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching total revenue", e);
            throw e;
        }
        return 0.0;
    }

    public int getTotalVehicles() throws SQLException {
        String query = "SELECT COUNT(*) FROM vehicles";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(query); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching total vehicles", e);
            throw e;
        }
        return 0;
    }

    public int getAvailableVehicles() throws SQLException {
        String query = "SELECT COUNT(*) FROM vehicles WHERE availability = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setBoolean(1, true);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching available vehicles", e);
            throw e;
        }
        return 0;
    }

    public int getTotalClients() throws SQLException {
        String query = "SELECT COUNT(*) FROM client WHERE isDeleted = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setBoolean(1, false);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Error fetching total clients", e);
            throw e;
        }
        return 0;
    }
}
