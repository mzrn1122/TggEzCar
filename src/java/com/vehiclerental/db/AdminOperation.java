/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.vehiclerental.db;

import static com.vehiclerental.db.DBConnection.getConnection;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.ArrayList;
import com.vehiclerental.model.Booking;
import com.vehiclerental.model.Vehicle;
import com.vehiclerental.model.Payment;

/**
 *
 * @author Naim Najmi
 */
public class AdminOperation {

    private static final Logger LOGGER = Logger.getLogger(AdminOperation.class.getName());

    private User user;
    private Client client;
    private Admin admin;
    Connection connection = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;

    // Database connection
    private DBConnection db = new DBConnection();

    // Constructor
    public AdminOperation() {
    }

    public User getUser() {
        return this.user;
    }

    public void setUser(User user) {
        this.user = user;
    }

    public Client getClient() {
        return this.client;
    }

    public void setClient(Client client) {
        this.client = client;
    }

    // Get all client level users in List
    public List<Client> getAllClientLevelUsers() throws SQLException {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        User user = null;
        Client client = null;

        try {
            LOGGER.log(Level.INFO, "Retrieving all client level users from the database.");
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve all client level users
            String sql = "SELECT * FROM client WHERE isDeleted = FALSE;";
            preparedStatement = connection.prepareStatement(sql);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // Create a list to hold the Client objects
            List<Client> clientList = new java.util.ArrayList<>();

            // Iterate through the result set and create Client objects
            while (resultSet.next()) {
                client = new Client();
                client.setUserID(resultSet.getString("userID"));
                client.setClientID(resultSet.getString("clientID"));
                client.setName(resultSet.getString("name"));
                client.setAddress(resultSet.getString("address"));
                client.setPhoneNumber(resultSet.getString("phoneNumber"));
                client.setEmail(resultSet.getString("email"));

                LOGGER.log(Level.FINE, "Found client: {0}", client);
                // Add the Client object to the list
                clientList.add(client);
            }

            LOGGER.log(Level.INFO, "Successfully retrieved {0} client level users.", clientList.size());
            // Return the list of Client objects
            return clientList;

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error retrieving client level users: {0}", e.getMessage());
            throw new RuntimeException("Database error while retrieving users: " + e.getMessage());
        } finally {
            // Close resources
            db.closeConnection(connection);
        }
    }

    // Get all admin users level in List
    public List<Admin> getAllAdminLevelUsers() throws SQLException {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        User user = null;
        Admin admin = null;

        try {
            LOGGER.log(Level.INFO, "Retrieving all admin level users from the database.");
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve all admin level users
            String sql = "SELECT * FROM administrator WHERE isDeleted = FALSE;";
            preparedStatement = connection.prepareStatement(sql);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // Create a list to hold the Admin objects
            List<Admin> adminList = new java.util.ArrayList<>();

            // Iterate through the result set and create Admin objects
            while (resultSet.next()) {
                admin = new Admin();
                admin.setUserID(resultSet.getString("userID"));
                admin.setAdminID(resultSet.getString("adminID"));
                admin.setName(resultSet.getString("name"));
                admin.setEmail(resultSet.getString("email"));

                LOGGER.log(Level.FINE, "Found admin: {0}", admin);
                // Add the Admin object to the list
                adminList.add(admin);
            }

            LOGGER.log(Level.INFO, "Successfully retrieved {0} admin level users.", adminList.size());
            // Return the list of Admin objects
            return adminList;

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error retrieving admin level users: {0}", e.getMessage());
            throw new RuntimeException("Database error while retrieving users: " + e.getMessage());
        } finally {
            // Close resources
            db.closeConnection(connection);
        }
    }

    // Get admin data by adminID
    public Admin getAdminDataByAdminID(String adminID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        Admin admin = null;

        try {
            LOGGER.log(Level.INFO, "Retrieving admin data for adminID: {0}", adminID);
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve admin information by adminID
            String sql = "SELECT * FROM administrator WHERE adminID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, adminID);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, create an Admin object and populate it
            if (resultSet.next()) {
                admin = new Admin();
                admin.setUserID(resultSet.getString("userID"));
                admin.setAdminID(resultSet.getString("adminID"));
                admin.setName(resultSet.getString("name"));
                admin.setEmail(resultSet.getString("email"));
                admin.setProfileImagePath(resultSet.getString("profileImagePath"));
                admin.setPhoneNumber(resultSet.getString("phoneNumber"));
                LOGGER.log(Level.FINE, "Admin found: {0}", admin);
            } else {
                LOGGER.log(Level.WARNING, "No admin found with adminID: {0}", adminID);
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error retrieving admin data for adminID {0}: {1}",
                    new Object[]{adminID, e.getMessage()});
            throw new RuntimeException("Database error while retrieving admin: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        return admin;
    }

    public boolean registerUser(String username, String plainPassword, String email,
            String fullName, String address, String phoneNumber)
            throws SQLException, Exception {

        Connection connection = null;
        boolean registrationSuccess = false;
        long newUserId = -1;

        // SQL statements
        String sqlCheckUser = "SELECT userID FROM user WHERE username = ?";
        String sqlInsertUser = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
        String sqlInsertClient = "INSERT INTO client (userID, name, address, phonenumber, email) VALUES (?, ?, ?, ?, ?)";

        try {
            LOGGER.log(Level.INFO, "Registering new user with username: {0}", username);
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);

            // 1. Check if username already exists
            try (PreparedStatement psCheck = connection.prepareStatement(sqlCheckUser)) {
                psCheck.setString(1, username);
                try (ResultSet rs = psCheck.executeQuery()) {
                    if (rs.next()) {
                        LOGGER.log(Level.WARNING, "Username already exists: {0}", username);
                        connection.rollback();
                        return false;
                    }
                }
            }

            // 2. Insert into 'user' table
            try (PreparedStatement psUser = connection.prepareStatement(sqlInsertUser,
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, username);
                psUser.setString(2, plainPassword);
                psUser.setString(3, "Client");

                int userRowsAffected = psUser.executeUpdate();
                if (userRowsAffected == 0) {
                    throw new SQLException("Creating user failed, no rows affected.");
                }

                // Retrieve the generated userID
                try (ResultSet generatedKeys = psUser.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        newUserId = generatedKeys.getLong(1);
                        LOGGER.log(Level.FINE, "Generated userID: {0}", newUserId);
                    } else {
                        throw new SQLException("Creating user failed, no ID obtained.");
                    }
                }
            }

            // 3. Insert into 'client' table using the obtained userID
            if (newUserId <= 0) {
                throw new SQLException("Failed to get valid userID after user insert.");
            }

            try (PreparedStatement psClient = connection.prepareStatement(sqlInsertClient)) {
                psClient.setLong(1, newUserId);
                psClient.setString(2, fullName);
                psClient.setString(3, address);
                psClient.setString(4, phoneNumber);
                psClient.setString(5, email);

                int clientRowsAffected = psClient.executeUpdate();
                if (clientRowsAffected == 0) {
                    throw new SQLException("Creating client details failed, no rows affected.");
                }
            }

            // Commit Transaction
            connection.commit();
            registrationSuccess = true;
            LOGGER.log(Level.INFO, "User registered successfully with userID: {0}", newUserId);

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error during registration for user {0}: {1}",
                    new Object[]{username, e.getMessage()});
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to error for user: {0}", username);
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for user {0}: {1}",
                            new Object[]{username, ex.getMessage()});
                }
            }
            throw e;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Non-DB error during registration for user {0}: {1}",
                    new Object[]{username, e.getMessage()});
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to non-DB error for user: {0}", username);
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for user {0}: {1}",
                            new Object[]{username, ex.getMessage()});
                }
            }
            throw e;
        } finally {
            if (connection != null) {
                try {
                    connection.setAutoCommit(true);
                    DBConnection.closeConnection(connection);
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing connection/resetting autoCommit: {0}", e.getMessage());
                }
            }
        }

        return registrationSuccess;
    }

    // Method to register walk-in customer, parameter of Client and User object
    public boolean registerWalkInCustomer(Client client, User user) throws SQLException, Exception {
        Connection connection = null;
        boolean registrationSuccess = false;
        long newUserId = -1;

        // User info
        String userName = user.getUsername();
        String plainPassword = "Temp123!";
        String hashedPassword = hashPasswordSHA256(plainPassword);
        String role = "Client";

        // Client details
        String clientName = client.getName();
        String address = client.getAddress();
        String phoneNumber = client.getPhoneNumber();
        String email = client.getEmail();

        try {
            LOGGER.log(Level.INFO, "Registering walk-in customer with username: {0}", userName);
            // Start Transaction
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);

            // 1. Insert into 'user' table
            String sqlInsertUser = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
            try (PreparedStatement psUser = connection.prepareStatement(sqlInsertUser,
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, userName);
                psUser.setString(2, hashedPassword);
                psUser.setString(3, role);

                int rows = psUser.executeUpdate();
                if (rows == 0) {
                    throw new SQLException("User insert failed, no rows affected.");
                }

                try (ResultSet generatedKeys = psUser.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        newUserId = generatedKeys.getLong(1);
                        LOGGER.log(Level.FINE, "Generated userID for walk-in customer: {0}", newUserId);
                    } else {
                        throw new SQLException("Creating user failed, no ID obtained.");
                    }
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Database error during user insert for walk-in customer {0}: {1}",
                        new Object[]{userName, e.getMessage()});
                connection.rollback();
                throw e;
            }

            // 2. Insert into 'client' table
            String sqlInsertClient = "INSERT INTO client (userID, name, address, phonenumber, email) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement psClient = connection.prepareStatement(sqlInsertClient)) {
                psClient.setLong(1, newUserId);
                psClient.setString(2, clientName);
                psClient.setString(3, address);
                psClient.setString(4, phoneNumber);
                psClient.setString(5, email);

                int rows = psClient.executeUpdate();
                if (rows == 0) {
                    throw new SQLException("Client insert failed, no rows affected.");
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Database error during client insert for walk-in customer {0}: {1}",
                        new Object[]{userName, e.getMessage()});
                connection.rollback();
                throw e;
            }

            // Commit Transaction
            connection.commit();
            registrationSuccess = true;
            LOGGER.log(Level.INFO, "Walk-in customer registered successfully with userID: {0}", newUserId);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error during registration for walk-in customer {0}: {1}",
                    new Object[]{userName, e.getMessage()});
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to DB error for user: {0}", userName);
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for user {0}: {1}",
                            new Object[]{userName, ex.getMessage()});
                }
            }
            throw e;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Non-DB error during registration for walk-in customer {0}: {1}",
                    new Object[]{userName, e.getMessage()});
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to non-DB error for user: {0}", userName);
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for user {0}: {1}",
                            new Object[]{userName, ex.getMessage()});
                }
            }
            throw e;
        } finally {
            if (connection != null) {
                try {
                    connection.setAutoCommit(true);
                    DBConnection.closeConnection(connection);
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing connection/resetting autoCommit: {0}", e.getMessage());
                }
            }
        }
        return registrationSuccess;
    }

    // Method to register walk-in admin
    public boolean registerWalkInAdmin(Admin admin, User user) throws SQLException, Exception {
        Connection connection = null;
        boolean registrationSuccess = false;
        long newUserId = -1;

        // User info
        String userName = user.getUsername();
        String plainPassword = "Temp123!";
        String hashedPassword = hashPasswordSHA256(plainPassword);
        String role = "Admin";

        // Admin details
        String adminName = admin.getName();
        String email = admin.getEmail();
        String phoneNumber = admin.getPhoneNumber();

        try {
            LOGGER.log(Level.INFO, "Registering walk-in admin with username: {0}", userName);
            // Start Transaction
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);

            // 1. Insert into 'user' table
            String sqlInsertUser = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
            try (PreparedStatement psUser = connection.prepareStatement(sqlInsertUser,
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, userName);
                psUser.setString(2, hashedPassword);
                psUser.setString(3, role);

                int rows = psUser.executeUpdate();
                if (rows == 0) {
                    throw new SQLException("User insert failed, no rows affected.");
                }

                try (ResultSet generatedKeys = psUser.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        newUserId = generatedKeys.getLong(1);
                        LOGGER.log(Level.FINE, "Generated userID for walk-in admin: {0}", newUserId);
                    } else {
                        throw new SQLException("Creating user failed, no ID obtained.");
                    }
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Database error during user insert for walk-in admin {0}: {1}",
                        new Object[]{userName, e.getMessage()});
                connection.rollback();
                throw e;
            }

            // 2. Insert into 'administrator' table
            String sqlInsertAdmin = "INSERT INTO administrator (userID, name, email, phoneNumber, status) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement psAdmin = connection.prepareStatement(sqlInsertAdmin)) {
                psAdmin.setLong(1, newUserId);
                psAdmin.setString(2, adminName);
                psAdmin.setString(3, email);
                psAdmin.setString(4, phoneNumber);
                psAdmin.setString(5, "non active");

                int rows = psAdmin.executeUpdate();
                if (rows == 0) {
                    throw new SQLException("Admin insert failed, no rows affected.");
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Database error during admin insert for walk-in admin {0}: {1}",
                        new Object[]{userName, e.getMessage()});
                connection.rollback();
                throw e;
            }

            // Commit Transaction
            connection.commit();
            registrationSuccess = true;
            LOGGER.log(Level.INFO, "Walk-in admin registered successfully with userID: {0}", newUserId);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error during registration for walk-in admin {0}: {1}",
                    new Object[]{userName, e.getMessage()});
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to DB error for user: {0}", userName);
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for user {0}: {1}",
                            new Object[]{userName, ex.getMessage()});
                }
            }
            throw e;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Non-DB error during registration for walk-in admin {0}: {1}",
                    new Object[]{userName, e.getMessage()});
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to non-DB error for user: {0}", userName);
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for user {0}: {1}",
                            new Object[]{userName, ex.getMessage()});
                }
            }
            throw e;
        } finally {
            if (connection != null) {
                try {
                    connection.setAutoCommit(true);
                    DBConnection.closeConnection(connection);
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing connection/resetting autoCommit: {0}", e.getMessage());
                }
            }
        }
        return registrationSuccess;
    }

    // Helper method to hash a password with SHA-256
    private String hashPasswordSHA256(String password) throws NoSuchAlgorithmException {
        LOGGER.log(Level.FINE, "Hashing password for registration.");
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] hashBytes = md.digest(password.getBytes());
        StringBuilder sb = new StringBuilder();
        for (byte b : hashBytes) {
            sb.append(String.format("%02x", b));
        }
        String hashedPassword = sb.toString();
        LOGGER.log(Level.FINE, "Password hashed successfully.");
        return hashedPassword;
    }

    // Update client details by Client object
    public boolean updateClientDetails(Client client) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            LOGGER.log(Level.INFO, "Starting client details update for clientID: {0}", client.getClientID());
            LOGGER.log(Level.FINE,
                    "Client details to update - Name: {0}, Email: {1}, Phone: {2}, Address: {3}, ProfileImage: {4}",
                    new Object[]{client.getName(), client.getEmail(), client.getPhoneNumber(),
                        client.getAddress(), client.getProfileImagePath()});

            connection = DBConnection.getConnection();
            connection.setAutoCommit(false); // Start transaction
            LOGGER.log(Level.FINE, "Database connection established and transaction started");

            // SQL query to update client details
            String sql = "UPDATE client SET name = ?, address = ?, phonenumber = ?, email = ?, profileImagePath = ? WHERE clientID = ?";
            LOGGER.log(Level.FINE, "Preparing SQL statement: {0}", sql);

            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, client.getName());
            preparedStatement.setString(2, client.getAddress());
            preparedStatement.setString(3, client.getPhoneNumber());
            preparedStatement.setString(4, client.getEmail());
            preparedStatement.setString(5, client.getProfileImagePath());
            preparedStatement.setString(6, client.getClientID());
            LOGGER.log(Level.FINE, "SQL statement parameters set successfully");

            int rowsAffected = preparedStatement.executeUpdate();
            LOGGER.log(Level.FINE, "SQL update executed, rows affected: {0}", rowsAffected);

            connection.commit(); // Commit transaction
            LOGGER.log(Level.FINE, "Transaction committed successfully");

            if (rowsAffected > 0) {
                LOGGER.log(Level.INFO, "Client details updated successfully for clientID: {0}", client.getClientID());
                return true;
            } else {
                LOGGER.log(Level.WARNING, "No client found with clientID: {0}", client.getClientID());
                return false;
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "SQL Exception occurred while updating client details: {0}", e.getMessage());
            if (connection != null) {
                try {
                    LOGGER.log(Level.WARNING, "Rolling back transaction due to DB error for clientID: {0}",
                            client.getClientID());
                    connection.rollback();
                    LOGGER.log(Level.FINE, "Transaction rollback completed");
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Rollback failed for clientID {0}: {1}",
                            new Object[]{client.getClientID(), ex.getMessage()});
                }
            }
            LOGGER.log(Level.SEVERE, "Error updating client details for clientID {0}: {1}",
                    new Object[]{client.getClientID(), e.getMessage()});
            throw new RuntimeException("Database error while updating client details: " + e.getMessage());
        } finally {
            if (connection != null) {
                try {
                    connection.setAutoCommit(true);
                    LOGGER.log(Level.FINE, "AutoCommit reset to true");
                    if (preparedStatement != null) {
                        preparedStatement.close();
                        LOGGER.log(Level.FINE, "PreparedStatement closed");
                    }
                    DBConnection.closeConnection(connection);
                    LOGGER.log(Level.FINE, "Database connection closed");
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                }
            }
        }
    }

    // Delete client by clientID
    public boolean deleteClientByClientID(String clientID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            LOGGER.log(Level.INFO, "Deleting client with clientID: {0}", clientID);
            connection = DBConnection.getConnection();

            // SQL to delete from client table
            String sql = "DELETE FROM client WHERE clientID = ?";
            // SQL to delete from user table
            String sql2 = "DELETE FROM user WHERE userID = (SELECT userID FROM client WHERE clientID = ?)";

            // Prepare statement for client deletion
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, clientID);

            int rowsAffected = preparedStatement.executeUpdate();

            // Prepare statement for user deletion
            PreparedStatement preparedStatement2 = connection.prepareStatement(sql2);
            preparedStatement2.setString(1, clientID);
            int rowsAffected2 = preparedStatement2.executeUpdate();

            // Check if any rows were affected
            if (rowsAffected > 0 && rowsAffected2 > 0) {
                LOGGER.log(Level.INFO, "Client deleted successfully with clientID: {0}", clientID);
                return true;
            } else {
                LOGGER.log(Level.WARNING, "No client found with clientID: {0}", clientID);
                return false;
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting client with clientID {0}: {1}",
                    new Object[]{clientID, e.getMessage()});
            throw new RuntimeException("Database error while deleting client: " + e.getMessage());
        } finally {
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
    }

    // Method to (soft) delete client by clientID
    public boolean softDeleteClientByClientID(String clientID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            LOGGER.log(Level.INFO, "Soft deleting client with clientID: {0}", clientID);
            connection = DBConnection.getConnection();

            // SQL query to soft delete client by clientID
            String sql = "UPDATE client SET isDeleted = TRUE WHERE clientID = ?";

            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, clientID);

            int rowsAffected = preparedStatement.executeUpdate();

            if (rowsAffected > 0) {
                LOGGER.log(Level.INFO, "Client soft deleted successfully with clientID: {0}", clientID);
                return true;
            } else {
                LOGGER.log(Level.WARNING, "No client found with clientID: {0}", clientID);
                return false;
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error soft deleting client with clientID {0}: {1}",
                    new Object[]{clientID, e.getMessage()});
            throw new RuntimeException("Database error while soft deleting client: " + e.getMessage());
        } finally {
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
    }

    // Method to soft delete admin by adminID
    public boolean softDeleteAdminByAdminID(String adminID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            LOGGER.log(Level.INFO, "Starting soft delete operation for admin with adminID: {0}", adminID);
            connection = DBConnection.getConnection();
            LOGGER.log(Level.FINE, "Database connection established");

            // SQL query to soft delete admin by adminID
            String sql = "UPDATE administrator SET isDeleted = TRUE WHERE adminID = ?";
            LOGGER.log(Level.FINE, "Preparing SQL statement: {0}", sql);

            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, adminID);
            LOGGER.log(Level.FINE, "SQL parameters set - adminID: {0}", adminID);

            int rowsAffected = preparedStatement.executeUpdate();
            LOGGER.log(Level.FINE, "SQL update executed - rows affected: {0}", rowsAffected);

            if (rowsAffected > 0) {
                LOGGER.log(Level.INFO, "Admin successfully soft deleted - adminID: {0}", adminID);
                return true;
            } else {
                LOGGER.log(Level.WARNING, "No admin record found to delete - adminID: {0}", adminID);
                return false;
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error during admin soft delete operation - adminID: {0}, Error: {1}",
                    new Object[]{adminID, e.getMessage()});
            throw new RuntimeException("Database error while soft deleting admin: " + e.getMessage());
        } finally {
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                    LOGGER.log(Level.FINE, "PreparedStatement closed successfully");
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                    LOGGER.log(Level.FINE, "Database connection closed successfully");
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
    }

    // Method to get admin details by userID
    public Admin getAdminDetailsByUserID(String userID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        Admin admin = null;

        try {
            LOGGER.log(Level.INFO, "Retrieving admin details for userID: {0}", userID);
            connection = DBConnection.getConnection();

            // SQL query to retrieve admin details by userID
            String sql = "SELECT * FROM administrator WHERE userID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, userID);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, create an Admin object and populate it
            if (resultSet.next()) {
                admin = new Admin();
                admin.setUserID(resultSet.getString("userID"));
                admin.setAdminID(resultSet.getString("adminID"));
                admin.setName(resultSet.getString("name"));
                admin.setEmail(resultSet.getString("email"));
                admin.setProfileImagePath(resultSet.getString("profileImagePath"));
                admin.setPhoneNumber(resultSet.getString("phoneNumber"));
                LOGGER.log(Level.FINE, "Admin found: {0}", admin);
            } else {
                LOGGER.log(Level.WARNING, "No admin found with userID: {0}", userID);
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error retrieving admin details for userID {0}: {1}",
                    new Object[]{userID, e.getMessage()});
            throw new RuntimeException("Database error while retrieving admin details: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        return admin;
    }

    // Method to update admin details using Admin object
    public boolean updateAdminDetails(Admin admin) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            LOGGER.log(Level.INFO, "Starting admin details update for adminID: {0}", admin.getAdminID());
            connection = DBConnection.getConnection();

            // SQL query to update admin details
            String sql = "UPDATE administrator SET name = ?, email = ?, profileImagePath = ?, phoneNumber = ? WHERE adminID = ?";
            LOGGER.log(Level.FINE, "Preparing SQL update statement: {0}", sql);

            preparedStatement = connection.prepareStatement(sql);

            // Log parameter values before setting
            LOGGER.log(Level.FINE,
                    "Setting parameters - Name: {0}, Email: {1}, ProfileImagePath: {2}, PhoneNumber: {3}, AdminID: {4}",
                    new Object[]{admin.getName(), admin.getEmail(), admin.getProfileImagePath(),
                        admin.getPhoneNumber(), admin.getAdminID()});

            preparedStatement.setString(1, admin.getName());
            preparedStatement.setString(2, admin.getEmail());
            preparedStatement.setString(3, admin.getProfileImagePath());
            preparedStatement.setString(4, admin.getPhoneNumber());
            preparedStatement.setString(5, admin.getAdminID());

            LOGGER.log(Level.FINE, "Executing update statement");
            int rowsAffected = preparedStatement.executeUpdate();
            LOGGER.log(Level.FINE, "Update completed. Rows affected: {0}", rowsAffected);

            if (rowsAffected > 0) {
                LOGGER.log(Level.INFO, "Admin details updated successfully for adminID: {0}", admin.getAdminID());
                return true;
            } else {
                LOGGER.log(Level.WARNING, "No admin found with adminID: {0}", admin.getAdminID());
                return false;
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating admin details for adminID {0}: {1}",
                    new Object[]{admin.getAdminID(), e.getMessage()});
            throw new RuntimeException("Database error while updating admin details: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                    LOGGER.log(Level.FINE, "PreparedStatement closed successfully");
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                    LOGGER.log(Level.FINE, "Database connection closed successfully");
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
    }

    // Get client data by clientID
    public Client getClientDataByClientID(String clientID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        Client client = null;

        try {
            LOGGER.log(Level.INFO, "Retrieving client data for clientID: {0}", clientID);
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve client information by clientID
            String sql = "SELECT * FROM client WHERE clientID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, clientID);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, create a Client object and populate it
            if (resultSet.next()) {
                client = new Client();
                client.setUserID(resultSet.getString("userID"));
                client.setClientID(resultSet.getString("clientID"));
                client.setName(resultSet.getString("name"));
                client.setAddress(resultSet.getString("address"));
                client.setPhoneNumber(resultSet.getString("phoneNumber"));
                client.setEmail(resultSet.getString("email"));
                client.setProfileImagePath(resultSet.getString("profileImagePath"));
                LOGGER.log(Level.FINE, "Client found: {0}", client);
            } else {
                LOGGER.log(Level.WARNING, "No client found with clientID: {0}", clientID);
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error retrieving client data for clientID {0}: {1}",
                    new Object[]{clientID, e.getMessage()});
            throw new RuntimeException("Database error while retrieving client: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        return client;
    }

    // Update admin profile picture
    public boolean updateAdminProfilePicture(String adminID, String profileImagePath) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            LOGGER.log(Level.INFO, "Updating admin profile picture for adminID: {0}", adminID);
            connection = DBConnection.getConnection();

            // SQL query to update admin profile picture
            String sql = "UPDATE administrator SET profileImagePath = ? WHERE adminID = ?";

            preparedStatement = connection.prepareStatement(sql);

            preparedStatement.setString(1, profileImagePath);
            preparedStatement.setString(2, adminID);

            int rowsAffected = preparedStatement.executeUpdate();

            if (rowsAffected > 0) {
                LOGGER.log(Level.INFO, "Admin profile picture updated successfully for adminID: {0}", adminID);
                return true;
            } else {
                LOGGER.log(Level.WARNING, "No admin found with adminID: {0}", adminID);
                return false;
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating admin profile picture for adminID {0}: {1}",
                    new Object[]{adminID, e.getMessage()});
            throw new RuntimeException("Database error while updating admin profile picture: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
    }

    // Get admin profile picture
    public String getAdminProfilePicture(String adminID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        String profileImagePath = null;

        try {
            LOGGER.log(Level.INFO, "Retrieving admin profile picture for adminID: {0}", adminID);
            connection = DBConnection.getConnection();

            // SQL query to retrieve admin profile picture
            String sql = "SELECT profileImagePath FROM administrator WHERE adminID = ?";

            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, adminID);

            resultSet = preparedStatement.executeQuery();

            if (resultSet.next()) {
                profileImagePath = resultSet.getString("profileImagePath");
                LOGGER.log(Level.FINE, "Profile picture path retrieved for adminID {0}: {1}",
                        new Object[]{adminID, profileImagePath});
            } else {
                LOGGER.log(Level.WARNING, "No profile picture found for adminID: {0}", adminID);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error retrieving admin profile picture for adminID {0}: {1}",
                    new Object[]{adminID, e.getMessage()});
            throw new RuntimeException("Database error while retrieving admin profile picture: " + e.getMessage());
        } finally {
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
        return profileImagePath;
    }

    // Get client profile picture
    public String getClientProfilePicture(String clientID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        String profileImagePath = null;

        try {
            connection = DBConnection.getConnection();

            // SQL query to retrieve client profile picture
            String sql = "SELECT profileImagePath FROM client WHERE clientID = ?";

            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, clientID);

            resultSet = preparedStatement.executeQuery();

            if (resultSet.next()) {
                profileImagePath = resultSet.getString("profileImagePath");
            }
        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving client profile picture: " + e.getMessage());
        } finally {
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
        return profileImagePath;
    }

    // Update client profile picture
    public boolean updateClientProfilePicture(String clientID, String profileImagePath) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;

        try {
            connection = DBConnection.getConnection();

            // SQL query to update client profile picture
            String sql = "UPDATE client SET profileImagePath = ? WHERE clientID = ?";

            preparedStatement = connection.prepareStatement(sql);

            preparedStatement.setString(1, profileImagePath);
            preparedStatement.setString(2, clientID);

            int rowsAffected = preparedStatement.executeUpdate();

            return rowsAffected > 0;

        } catch (SQLException e) {
            throw new RuntimeException("Database error while updating client profile picture: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
    }

    // Method to get all booking details, return booking ArrayList
    public ArrayList<Booking> getAllBookingDetails() {
        ArrayList<Booking> bookingList = new ArrayList<>();
        try {
            connection = getConnection();
            // From booking table, booking vehicle table, and payment table
            preparedStatement = connection.prepareStatement("SELECT * FROM Booking b "
                    + "JOIN BookingVehicle bv ON b.bookingID = bv.bookingID "
                    + "JOIN Payment p ON b.bookingID = p.bookingID");
            resultSet = preparedStatement.executeQuery();
            while (resultSet.next()) {
                Booking booking = new Booking();
                booking.setBookingId(resultSet.getString("bookingID"));
                booking.setClientId(resultSet.getString("clientID"));
                booking.setVehicleId(resultSet.getString("vehicleId"));
                booking.setAssignedDate(resultSet.getString("assignedDate"));
                booking.setBookingDate(resultSet.getString("bookingDate"));
                booking.setBookingStartDate(resultSet.getString("startDate"));
                booking.setBookingEndDate(resultSet.getString("endDate"));
                booking.setActualReturnDate(resultSet.getString("actualReturnDate"));
                booking.setTotalCost(resultSet.getString("totalCost"));
                booking.setBookingStatus(resultSet.getString("bookingStatus"));
                bookingList.add(booking);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving all booking details: " + e.getMessage());
        } finally {
            // Close resources
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    connection.close();
                }
            } catch (SQLException ex) {
                throw new RuntimeException("Error closing database resources: " + ex.getMessage());
            }
        }
        return bookingList;
    }

    public Booking getBookingByBookingId(String bookingId) {
        Booking booking = null;
        try {
            connection = getConnection();
            preparedStatement = connection.prepareStatement("SELECT p.paymentID, p.paymentType, p.amount, p.paymentStatus, p.referenceNo, "
                            + "p.paymentDate, p.invoiceNumber, p.handledBy, p.proofOfPayment, "
                            + "b.bookingID, b.clientID, b.bookingDate, b.startDate, b.endDate, "
                            + "b.actualReturnDate, b.totalCost, b.bookingStatus, "
                            + "bv.vehicleID, bv.assignedDate "
                            + "FROM Payment p "
                            + "JOIN Booking b ON p.bookingID = b.bookingID "
                            + "JOIN BookingVehicle bv ON b.bookingID = bv.bookingID "
                            + "WHERE p.bookingID = ?");
            preparedStatement.setString(1, bookingId);
            resultSet = preparedStatement.executeQuery();
            
            if (resultSet.next()) {
                booking = new Booking();
                booking.setBookingId(resultSet.getString("bookingID"));
                booking.setClientId(resultSet.getString("clientID"));
                booking.setVehicleId(resultSet.getString("vehicleId"));
                booking.setAssignedDate(resultSet.getString("assignedDate"));
                booking.setBookingDate(resultSet.getString("bookingDate"));
                booking.setBookingStartDate(resultSet.getString("startDate"));
                booking.setBookingEndDate(resultSet.getString("endDate"));
                booking.setActualReturnDate(resultSet.getString("actualReturnDate"));
                booking.setTotalCost(resultSet.getString("totalCost"));
                booking.setBookingStatus(resultSet.getString("bookingStatus"));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving booking: " + e.getMessage());
        }
        return booking;
    }

    public Vehicle getVehicleById(int vehicleId) {
        Vehicle vehicle = null;
        try {
            connection = getConnection();
            preparedStatement = connection.prepareStatement("SELECT * FROM vehicles WHERE vehicleID = ?");
            preparedStatement.setInt(1, vehicleId);
            resultSet = preparedStatement.executeQuery();
            
            if (resultSet.next()) {
                vehicle = new Vehicle();
                vehicle.setVehicleId(resultSet.getInt("vehicleID"));
                vehicle.setVehicleBrand(resultSet.getString("brand"));
                vehicle.setVehicleModel(resultSet.getString("model"));
                vehicle.setVehicleYear(resultSet.getInt("manufacturingYear"));
                vehicle.setVehicleAvailablity(resultSet.getBoolean("availability"));
                vehicle.setVehicleCategory(resultSet.getString("category"));
                vehicle.setVehicleMileage(resultSet.getInt("mileage"));
                vehicle.setVehicleRatePerDay(String.valueOf(resultSet.getDouble("ratePerDay")));
                vehicle.setVehicleRegistrationNo(resultSet.getString("registrationNo"));
                vehicle.setVehicleImagePath(resultSet.getString("vehicleImagePath"));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving vehicle: " + e.getMessage());
        }
        return vehicle;
    }

    public Payment getPaymentByBookingId(String bookingId) {
        Payment payment = null;
        try {
            connection = getConnection();
            preparedStatement = connection.prepareStatement("SELECT * FROM payment WHERE bookingID = ?");
            preparedStatement.setString(1, bookingId);
            resultSet = preparedStatement.executeQuery();
            
            if (resultSet.next()) {
                payment = new Payment();
                payment.setPaymentID(resultSet.getInt("paymentID"));
                payment.setBookingID(resultSet.getString("bookingID"));
                payment.setPaymentType(resultSet.getString("paymentType"));
                payment.setAmount(resultSet.getDouble("amount"));
                payment.setPaymentStatus(resultSet.getString("paymentStatus"));
                payment.setReferenceNo(resultSet.getString("referenceNo"));
                payment.setPaymentDate(resultSet.getString("paymentDate"));
                payment.setInvoiceNumber(resultSet.getString("invoiceNumber"));
                payment.setHandledBy(resultSet.getString("handledBy"));
                payment.setProofOfPayment(resultSet.getString("proofOfPayment"));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving payment: " + e.getMessage());
        }
        return payment;
    }

    public boolean updateBookingStatus(String bookingId, String newStatus) {
        boolean success = false;
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        
        try {
            LOGGER.log(Level.INFO, "Updating booking status for bookingID: {0} to {1}", new Object[]{bookingId, newStatus});
            connection = DBConnection.getConnection();
            
            // SQL query to update booking status
            String sql = "UPDATE booking SET bookingStatus = ? WHERE bookingID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, newStatus);
            preparedStatement.setString(2, bookingId);
            
            LOGGER.log(Level.INFO, "Executing SQL query: {0}", preparedStatement.toString());
            int rowsAffected = preparedStatement.executeUpdate();
            success = rowsAffected > 0;
            
            if (success) {
                LOGGER.log(Level.INFO, "Successfully updated booking {0} status to {1}", 
                    new Object[]{bookingId, newStatus});
            } else {
                LOGGER.log(Level.WARNING, "No booking found with ID: {0}", bookingId);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating booking status: {0}", e.getMessage());
            throw new RuntimeException("Error updating booking status: " + e.getMessage());
        } finally {
            try {
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    DBConnection.closeConnection(connection);
                }
                LOGGER.log(Level.FINE, "Database resources closed.");
            } catch (SQLException ex) {
                LOGGER.log(Level.WARNING, "Error closing database resources", ex);
            }
        }
        return success;
    }

    public boolean updateBooking(String bookingId, String startDate, String endDate, String totalCost, String adminid) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        boolean success = false;
        
        try {
            conn = getConnection();
            // Start transaction
            conn.setAutoCommit(false);
            
            // Update booking
            String bookingSql = "UPDATE Booking SET StartDate = ?, EndDate = ?, TotalCost = ? WHERE BookingId = ?";
            pstmt = conn.prepareStatement(bookingSql);
            pstmt.setString(1, startDate);
            pstmt.setString(2, endDate);
            pstmt.setString(3, totalCost);
            pstmt.setString(4, bookingId);
            
            int bookingRowsAffected = pstmt.executeUpdate();
            
            // Update payment if total cost changed
            if (bookingRowsAffected > 0) {
                String paymentSql = "UPDATE Payment SET Amount = ?, handledBy = ? WHERE BookingId = ?";
                pstmt = conn.prepareStatement(paymentSql);
                pstmt.setString(1, totalCost);
                pstmt.setString(2, adminid);
                pstmt.setString(3, bookingId);
                pstmt.executeUpdate();
            }
            
            // Commit transaction
            conn.commit();
            success = bookingRowsAffected > 0;
            
        }catch (SQLException e) {
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ex) {
                // Error rolling back transaction
            }
            // Error updating booking and payment
        }
         // Database driver not found
         finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (SQLException e) {
                // Error closing database resources
            }
        }
        
        return success;
    }

    public ArrayList<Client> getClientList() throws SQLException, ClassNotFoundException {
        ArrayList<Client> clientList = new ArrayList<>();
        try {
            connection = getConnection();
            preparedStatement = connection.prepareStatement("SELECT * FROM client");
            resultSet = preparedStatement.executeQuery();
            
            while (resultSet.next()) {
                Client client = new Client();
                client.setUserID(resultSet.getString("userID"));
                client.setClientID(resultSet.getString("clientID"));
                client.setName(resultSet.getString("name"));
                client.setAddress(resultSet.getString("address"));
                client.setPhoneNumber(resultSet.getString("phoneNumber"));
                client.setEmail(resultSet.getString("email"));
                client.setProfileImagePath(resultSet.getString("profileImagePath"));
                clientList.add(client);
            }
        } catch (SQLException e) {
            throw e;
        } finally {
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    connection.close();
                }
            } catch (SQLException ex) {
                // Error closing database resources
            }
        }
        return clientList;
    }

    // Fetch list of vehicles from the database in ArrayList, return ArrayList
    public ArrayList<Vehicle> getVehicleList() throws ClassNotFoundException, SQLException {
        ArrayList<Vehicle> vehicleList = new ArrayList<>();
        try {
            connection = getConnection();
            preparedStatement = connection.prepareStatement("SELECT * FROM vehicles WHERE isDeleted = 0");
            resultSet = preparedStatement.executeQuery();
            while (resultSet.next()) {
                Vehicle vehicle = new Vehicle(); // Create a new Vehicle object for each row
                vehicle.setVehicleId(resultSet.getInt("vehicleID"));
                vehicle.setVehicleModel(resultSet.getString("model"));
                vehicle.setVehicleBrand(resultSet.getString("brand"));
                vehicle.setVehicleYear(resultSet.getInt("manufacturingYear"));
                vehicle.setVehicleAvailablity(resultSet.getBoolean("availability"));
                vehicle.setVehicleCategory(resultSet.getString("category"));
                vehicle.setVehicleFuelType(resultSet.getString("fuelType"));
                vehicle.setTransmissionType(resultSet.getString("transmissionType"));
                vehicle.setVehicleMileage(resultSet.getInt("mileage"));
                vehicle.setVehicleRatePerDay(resultSet.getString("ratePerDay"));
                vehicle.setVehicleRegistrationNo(resultSet.getString("registrationNo"));
                vehicle.setVehicleImagePath(resultSet.getString("vehicleImagePath"));
                vehicleList.add(vehicle);
            }
        } catch (SQLException e) {
        } finally {
            // Close resources in a finally block to ensure they are always closed
            try {
                if (resultSet != null) {
                    resultSet.close();
                }
                if (preparedStatement != null) {
                    preparedStatement.close();
                }
                if (connection != null) {
                    connection.close();
                }
            } catch (SQLException ex) {
            }
        }
        return vehicleList;
    }

}
