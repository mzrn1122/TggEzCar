package com.vehiclerental.db;

import com.vehiclerental.db.Client;
import com.vehiclerental.db.User;
import com.vehiclerental.model.Vehicle;
import com.vehiclerental.model.Booking;
import com.vehiclerental.model.Payment;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;
import java.util.logging.Level;

public class DBOperation {

    // Logger for debugging
    private static final Logger logger = Logger.getLogger(DBOperation.class.getName());

    // Instance of DBConnection to manage database connections
    private DBConnection db;
    Connection connection = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;

    public DBOperation() {
        // Constructor
        this.db = new DBConnection();
    }

    public boolean validateUser(String username, String password) throws NoSuchAlgorithmException {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        boolean isValid = false;

        try {
            // Hash the plain password using SHA-256
            String hashedPassword = hashPasswordSHA256(password);

            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to check if the username and hashed password match
            String sql = "SELECT * FROM user WHERE username = ? AND password = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, username);
            preparedStatement.setString(2, hashedPassword);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, the credentials are valid
            if (resultSet.next()) {
                isValid = true;
                System.out.println("Login successful!");
            }

        } catch (SQLException e) {
            throw new RuntimeException("Database error during user validation: " + e.getMessage());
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
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        return isValid;
    }

    // Method to check whether user is using temporary password
    public boolean isUsingTemporaryPassword(String userID) throws NoSuchAlgorithmException {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        boolean isUsing = false;

        try {
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to check if the username and hashed password match
            String sql = "SELECT * FROM user WHERE userID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, userID);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // Compare to hashed temp of Temp123!
            if (resultSet.next()) {
                String hashedTemp = resultSet.getString("password");
                String hashedTemp123 = hashPasswordSHA256("Temp123!");
                if (hashedTemp.equals(hashedTemp123)) {
                    isUsing = true;
                } else {
                    isUsing = false;
                }
            }

        } catch (SQLException e) {
            throw new RuntimeException("Database error during user validation: " + e.getMessage());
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
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        return isUsing;
    }

    // Method to reset temporary password
    public boolean resetTemporaryPassword(String userID, String newPassword) throws NoSuchAlgorithmException {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        boolean isReset = false;

        try {
            // Get database connection
            connection = DBConnection.getConnection();

            // Hash the plain password using SHA-256
            String hashedPassword = hashPasswordSHA256(newPassword);

            // SQL query to check if the username and hashed password match
            String sql = "UPDATE user SET password = ? WHERE userID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, hashedPassword);
            preparedStatement.setString(2, userID);

            // Execute the query
            int rowsAffected = preparedStatement.executeUpdate();

            // If a record is found, the credentials are valid
            if (rowsAffected > 0) {
                isReset = true;
                System.out.println("Password reset successful!");
            }

        } catch (SQLException e) {
            throw new RuntimeException("Database error during user validation: " + e.getMessage());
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

        return isReset;
    }

    public boolean registerUser(String username, String plainPassword, String email,
            String fullName, String address, String phoneNumber)
            throws SQLException, Exception {

        Connection connection = null;
        PreparedStatement psCheck = null;
        PreparedStatement psUser = null;
        PreparedStatement psClient = null;
        ResultSet rs = null;
        ResultSet generatedKeys = null;
        boolean registrationSuccess = false;
        long newUserId = -1;

        String sqlCheckUser = "SELECT userID FROM user WHERE username = ?";
        String sqlInsertUser = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
        String sqlInsertClient = "INSERT INTO client (userID, name, address, phonenumber, email) VALUES (?, ?, ?, ?, ?)";

        try {
            // Get connection and start transaction
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);

            // Check if username exists
            psCheck = connection.prepareStatement(sqlCheckUser);
            psCheck.setString(1, username);
            rs = psCheck.executeQuery();

            if (rs.next()) {
                System.out.println("Username '" + username + "' already exists.");
                return false;
            }

            // Hash password and insert user
            String hashedPassword = hashPasswordSHA256(plainPassword);
            psUser = connection.prepareStatement(sqlInsertUser, PreparedStatement.RETURN_GENERATED_KEYS);
            psUser.setString(1, username);
            psUser.setString(2, hashedPassword);
            psUser.setString(3, "Client");

            int userRowsAffected = psUser.executeUpdate();
            if (userRowsAffected == 0) {
                throw new SQLException("Creating user failed, no rows affected.");
            }

            // Get generated user ID
            generatedKeys = psUser.getGeneratedKeys();
            if (!generatedKeys.next()) {
                throw new SQLException("Creating user failed, no ID obtained.");
            }
            newUserId = generatedKeys.getLong(1);

            // Insert client details
            psClient = connection.prepareStatement(sqlInsertClient);
            psClient.setLong(1, newUserId);
            psClient.setString(2, fullName);
            psClient.setString(3, address);
            psClient.setString(4, phoneNumber);
            psClient.setString(5, email);

            int clientRowsAffected = psClient.executeUpdate();
            if (clientRowsAffected == 0) {
                throw new SQLException("Creating client details failed, no rows affected.");
            }

            // Commit transaction
            connection.commit();
            registrationSuccess = true;
            System.out.println("User '" + username + "' registered successfully with userID: " + newUserId);

        } catch (SQLException e) {
            if (connection != null) {
                try {
                    connection.rollback();
                } catch (SQLException ex) {
                    throw new SQLException("Rollback failed: " + ex.getMessage(), ex);
                }
            }
            throw new SQLException("Database error during registration: " + e.getMessage(), e);
        } catch (Exception e) {
            if (connection != null) {
                try {
                    connection.rollback();
                } catch (SQLException ex) {
                    throw new SQLException("Rollback failed: " + ex.getMessage(), ex);
                }
            }
            throw new Exception("Registration failed: " + e.getMessage(), e);
        } finally {
            // Close all resources
            try {
                if (rs != null) {
                    rs.close();
                }
                if (generatedKeys != null) {
                    generatedKeys.close();
                }
                if (psCheck != null) {
                    psCheck.close();
                }
                if (psUser != null) {
                    psUser.close();
                }
                if (psClient != null) {
                    psClient.close();
                }
                if (connection != null) {
                    connection.setAutoCommit(true);
                    DBConnection.closeConnection(connection);
                }
            } catch (SQLException e) {
                throw new SQLException("Error closing resources: " + e.getMessage(), e);
            }
        }

        return registrationSuccess;
    }

    public boolean registerWalkInCustomer(String fullName, String email) throws SQLException, Exception {
        Connection connection = null;
        boolean registrationSuccess = false;
        long newUserId = -1;

        // You can generate a username (e.g., email prefix + timestamp) or leave it up
        // to your design
        String username = email.split("@")[0] + System.currentTimeMillis(); // e.g., "john.1684222345"
        String plainPassword = "Temp123!"; // Default temporary password
        String hashedPassword = hashPasswordSHA256(plainPassword);
        String role = "Client";

        String sqlInsertUser = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
        String sqlInsertClient = "INSERT INTO client (userID, name, address, phonenumber, email) VALUES (?, ?, ?, ?, ?)";

        try {
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);

            // Insert into 'user' table
            try (PreparedStatement psUser = connection.prepareStatement(sqlInsertUser,
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, username);
                psUser.setString(2, hashedPassword);
                psUser.setString(3, role);

                int rows = psUser.executeUpdate();
                if (rows == 0) {
                    throw new SQLException("User insert failed, no rows affected.");
                }

                try (ResultSet generatedKeys = psUser.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        newUserId = generatedKeys.getLong(1);
                    } else {
                        throw new SQLException("No userID returned.");
                    }
                }
            }

            // Insert into 'client' table with minimal info
            try (PreparedStatement psClient = connection.prepareStatement(sqlInsertClient)) {
                psClient.setLong(1, newUserId);
                psClient.setString(2, fullName);
                psClient.setString(3, ""); // Address not provided
                psClient.setString(4, ""); // Phone not provided
                psClient.setString(5, email);

                int clientRows = psClient.executeUpdate();
                if (clientRows == 0) {
                    throw new SQLException("Client insert failed.");
                }
            }

            connection.commit();
            registrationSuccess = true;
            System.out.println("Walk-in customer registered successfully: " + fullName + " (" + email + ")");
            System.out.println("Temporary Username: " + username + " | Password: " + plainPassword);

        } catch (Exception e) {
            if (connection != null) {
                connection.rollback();
            }
            throw e;
        } finally {
            if (connection != null) {
                connection.setAutoCommit(true);
                DBConnection.closeConnection(connection);
            }
        }

        return registrationSuccess;
    }

    // Helper method to hash a password with SHA-256
    private String hashPasswordSHA256(String password) throws NoSuchAlgorithmException {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] hashBytes = md.digest(password.getBytes());
        StringBuilder sb = new StringBuilder();
        for (byte b : hashBytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }

    // Get user information by username
    public User getUser(String username) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        User user = null;

        try {
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve user information by username
            String sql = "SELECT * FROM user WHERE username = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, username);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, create a User object and return it
            if (resultSet.next()) {
                user = new User();
                user.setUserID(resultSet.getString("userID"));
                user.setUsername(resultSet.getString("username"));
                user.setRole(resultSet.getString("role"));
            }

        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving user: " + e.getMessage());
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
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
        return user;
    }

    // Fetch user data by userID
    public User getUserDataByID(String userID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        User user = null;

        try {
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve user information by userID
            String sql = "SELECT * FROM user WHERE userID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, userID);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, create a User object and return it
            if (resultSet.next()) {
                user.setUserID(resultSet.getString("userID"));
                user.setUsername(resultSet.getString("username"));
                user.setRole(resultSet.getString("role"));

            } else {
                System.out.println("No user found with userID: " + userID);
            }

        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving user: " + e.getMessage());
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
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }
        System.out.println(user);
        return user;
    }

    // Fetch user data by userID
    public Client getClientDataByID(String userID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        Client client = null;

        try {
            // Get database connection
            connection = DBConnection.getConnection();

            // SQL query to retrieve user information by userID
            String sql = "SELECT * FROM client WHERE userID = ?";
            preparedStatement = connection.prepareStatement(sql);
            preparedStatement.setString(1, userID);

            // Execute the query
            resultSet = preparedStatement.executeQuery();

            // If a record is found, create a Client object and populate it
            if (resultSet.next()) {
                client = new Client(); // Instantiate the Client object
                client.setUserID(resultSet.getString("userID"));
                client.setClientID(resultSet.getString("clientID"));
                client.setName(resultSet.getString("name"));
                client.setAddress(resultSet.getString("address"));
                client.setPhoneNumber(resultSet.getString("phoneNumber"));
                client.setEmail(resultSet.getString("email"));
                client.setProfileImagePath(resultSet.getString("profileImagePath"));
            } else {
                System.out.println("No user found with userID: " + userID);
            }

        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving user: " + e.getMessage());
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
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        System.out.println(client);
        return client; // Returns populated Client object or null if not found
    }

    // Get client data by clientID
    public Client getClientDataByClientID(String clientID) {
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        Client client = null;

        try {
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
                client = new Client(); // Instantiate the Client object
                client.setUserID(resultSet.getString("userID"));
                client.setClientID(resultSet.getString("clientID"));
                client.setName(resultSet.getString("name"));
                client.setAddress(resultSet.getString("address"));
                client.setPhoneNumber(resultSet.getString("phoneNumber"));
                client.setEmail(resultSet.getString("email"));
                client.setProfileImagePath(resultSet.getString("profileImagePath"));
            } else {
                System.out.println("No client found with clientID: " + clientID);
            }

        } catch (SQLException e) {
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
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        System.out.println(client);
        return client; // Returns populated Client object or null if not found
    }

    // Update client details by Client object
    public boolean updateClientDetails(Client client) {

        Connection connection = null;
        PreparedStatement preparedStatement = null;

        // Log
        System.out.println("Updating client details for userID: " + client.getUserID());

        try {
            connection = DBConnection.getConnection();

            // SQL query to update client details
            String sql = "UPDATE client SET name = ?, address = ?, phonenumber = ?, email = ? WHERE clientID = ?";

            preparedStatement = connection.prepareStatement(sql);

            preparedStatement.setString(1, client.getName());
            preparedStatement.setString(2, client.getAddress());
            preparedStatement.setString(3, client.getPhoneNumber());
            preparedStatement.setString(4, client.getEmail());
            preparedStatement.setString(5, client.getUserID());

            int rowsAffected = preparedStatement.executeUpdate();

            return rowsAffected > 0; // Returns true if update was successful

        } catch (SQLException e) {
            // Log the error server-side
            throw new RuntimeException("Database error while updating client details: " + e.getMessage());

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

    /**
     * Updates the status of a payment and its associated booking
     *
     * @param paymentId The ID of the payment to update
     * @param status The new status to set
     * @param adminId The ID of the admin performing the update
     * @return true if update was successful, false otherwise
     */
    private static final Logger LOGGER = Logger.getLogger(DBOperation.class.getName());

    // update payment id based on id, update booking status based on booking id (payment id)
    public boolean updatePaymentStatus(String paymentId, String status, String adminId) {
        LOGGER.log(Level.INFO, "Starting payment status update for paymentId: {0}, status: {1}, adminId: {2}",
                new Object[]{paymentId, status, adminId});

        Connection connection = null;
        PreparedStatement paymentStatement = null;
        PreparedStatement bookingStatement = null;
        boolean success = false;

        try {
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false); // Start transaction
            LOGGER.log(Level.FINE, "Database connection established and transaction started");

            // First, verify the payment exists and is not deleted
            String checkSql = "SELECT paymentID FROM payment WHERE paymentID = ? AND isDeleted = 0";
            paymentStatement = connection.prepareStatement(checkSql);
            paymentStatement.setString(1, paymentId);
            ResultSet rs = paymentStatement.executeQuery();

            if (!rs.next()) {
                LOGGER.log(Level.WARNING, "Payment not found or already deleted for paymentId: {0}", paymentId);
                throw new SQLException("Payment not found or already deleted");
            }
            LOGGER.log(Level.FINE, "Payment verification successful");

            // Update the payment status and set handledBy
            String paymentSql = "UPDATE payment SET paymentStatus = ?, handledBy = ? WHERE paymentID = ?";
            paymentStatement = connection.prepareStatement(paymentSql);
            paymentStatement.setString(1, status);
            paymentStatement.setString(2, adminId);
            paymentStatement.setString(3, paymentId);

            int paymentRowsAffected = paymentStatement.executeUpdate();
            LOGGER.log(Level.FINE, "Payment status update affected {0} rows", paymentRowsAffected);

            // Update the associated booking status
            String bookingSql = "UPDATE booking SET bookingStatus = ? WHERE bookingID = (SELECT bookingID FROM payment WHERE paymentID = ?)";
            bookingStatement = connection.prepareStatement(bookingSql);
            // Set booking status based on payment status
            String bookingStatus;
            if (status.equals("Completed")) {
                bookingStatus = "Completed";
            } else if (status.equals("Failed")) {
                bookingStatus = "Cancelled";
            } else if (status.equals("Confirmed")) {
                bookingStatus = "Confirmed";
            } else {
                bookingStatus = "Pending";
            }
            bookingStatement.setString(1, bookingStatus);
            bookingStatement.setString(2, paymentId);

            int bookingRowsAffected = bookingStatement.executeUpdate();
            LOGGER.log(Level.FINE, "Booking status update affected {0} rows", bookingRowsAffected);

            if (paymentRowsAffected > 0 && bookingRowsAffected > 0) {
                connection.commit();
                success = true;
                LOGGER.log(Level.INFO, "Transaction committed successfully");
            } else {
                connection.rollback();
                LOGGER.log(Level.WARNING, "Transaction rolled back - no rows affected");
            }

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error during payment status update: {0}", e.getMessage());
            try {
                if (connection != null) {
                    connection.rollback();
                    LOGGER.log(Level.FINE, "Transaction rolled back after error");
                }
            } catch (SQLException ex) {
                LOGGER.log(Level.SEVERE, "Error during rollback: {0}", ex.getMessage());
                // Ignore rollback error
            }
            throw new RuntimeException("Error updating payment and booking status: " + e.getMessage());
        } finally {
            try {
                if (bookingStatement != null) {
                    bookingStatement.close();
                }
                if (paymentStatement != null) {
                    paymentStatement.close();
                }
                if (connection != null) {
                    connection.setAutoCommit(true);
                    DBConnection.closeConnection(connection);
                }
                LOGGER.log(Level.FINE, "Database resources closed successfully");
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error closing database resources: {0}", e.getMessage());
                throw new RuntimeException("Error closing database resources: " + e.getMessage());
            }
        }

        LOGGER.log(Level.INFO, "Payment status update completed with success: {0}", success);
        return success;
    }

    // Fetch list of vehicles from the database in ArrayList, return ArrayList
    public ArrayList<Vehicle> getVehicleList() throws ClassNotFoundException, SQLException {
        ArrayList<Vehicle> vehicleList = new ArrayList<>();
        try {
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

    // Method to get payments by booking ID, return booking object
    public Booking getBookingByBookingId(String bookingID) {
        Booking booking = null;
        try {
            connection = DBConnection.getConnection();
            preparedStatement = connection
                    .prepareStatement("SELECT p.paymentID, p.paymentType, p.amount, p.paymentStatus, p.referenceNo, "
                            + "p.paymentDate, p.invoiceNumber, p.handledBy, p.proofOfPayment, "
                            + "b.bookingID, b.clientID, b.bookingDate, b.startDate, b.endDate, "
                            + "b.actualReturnDate, b.totalCost, b.bookingStatus, "
                            + "bv.vehicleID, bv.assignedDate "
                            + "FROM Payment p "
                            + "JOIN Booking b ON p.bookingID = b.bookingID "
                            + "JOIN BookingVehicle bv ON b.bookingID = bv.bookingID "
                            + "WHERE p.bookingID = ?");
            preparedStatement.setString(1, bookingID);
            logger.log(Level.INFO, "Executing SQL query: {0}", preparedStatement.toString());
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
            logger.log(Level.SEVERE, "Database error while retrieving payment details: {0}", e.getMessage());
            throw new RuntimeException("Database error while retrieving payment details: " + e.getMessage());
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
                logger.log(Level.FINE, "Database resources closed.");
            } catch (SQLException ex) {
                logger.log(Level.WARNING, "Error closing database resources", ex);
            }
        }
        return booking;
    }

    // Method to get payment details by payment ID, return payment object
    public Payment getPaymentById(String paymentID) {
        Payment payment = null;
        try {
            connection = DBConnection.getConnection();
            preparedStatement = connection
                    .prepareStatement("SELECT p.paymentID, p.paymentType, p.amount, p.paymentStatus, p.referenceNo, "
                            + "p.paymentDate, p.invoiceNumber, p.handledBy, p.proofOfPayment, "
                            + "b.bookingID, b.clientID, b.bookingDate, b.startDate, b.endDate, "
                            + "b.actualReturnDate, b.totalCost, b.bookingStatus, "
                            + "bv.vehicleID, bv.assignedDate "
                            + "FROM Payment p "
                            + "JOIN Booking b ON p.bookingID = b.bookingID "
                            + "JOIN BookingVehicle bv ON b.bookingID = bv.bookingID "
                            + "WHERE p.paymentID = ?");
            preparedStatement.setString(1, paymentID);
            logger.log(Level.INFO, "Executing SQL query: {0}", preparedStatement.toString());
            resultSet = preparedStatement.executeQuery();
            if (resultSet.next()) {
                payment = new Payment();
                payment.setPaymentID(resultSet.getInt("paymentID"));
                payment.setBookingID(resultSet.getString("b.bookingID"));
                payment.setPaymentType(resultSet.getString("paymentType"));
                payment.setAmount(resultSet.getDouble("amount"));
                payment.setPaymentStatus(resultSet.getString("paymentStatus"));
                payment.setReferenceNo(resultSet.getString("referenceNo"));
                payment.setPaymentDate(resultSet.getString("paymentDate"));
                payment.setInvoiceNumber(resultSet.getString("invoiceNumber"));
                payment.setHandledBy(resultSet.getString("handledBy"));
                payment.setProofOfPayment(resultSet.getString("proofOfPayment"));
                logger.log(Level.INFO, "Retrieved payment details for payment ID: {0}", paymentID);
            } else {
                logger.log(Level.WARNING, "No payment found with payment ID: {0}", paymentID);
            }

        } catch (SQLException e) {
            logger.log(Level.SEVERE, "Database error while retrieving payment details: {0}", e.getMessage());
            throw new RuntimeException("Database error while retrieving payment details: " + e.getMessage());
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
                logger.log(Level.FINE, "Database resources closed.");
            } catch (SQLException ex) {
                logger.log(Level.WARNING, "Error closing database resources", ex);
            }
        }
        return payment;
    }

    public boolean cancelBooking(String bookingId) throws SQLException, ClassNotFoundException {
        Connection connection = null;
        try {
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);

            // Prepare statements for updating both booking and payment tables
            String bookingUpdateQuery = "UPDATE booking SET bookingStatus = ? WHERE bookingID = ?";
            String paymentUpdateQuery = "UPDATE payment SET paymentStatus = ? WHERE bookingID = ?";

            try (PreparedStatement bookingStatement = connection.prepareStatement(bookingUpdateQuery); PreparedStatement paymentStatement = connection.prepareStatement(paymentUpdateQuery)) {

                LOGGER.info("Preparing BOOKING table update query for cancellation");
                bookingStatement.setString(1, "Cancelled");
                bookingStatement.setString(2, bookingId);

                LOGGER.info("Preparing PAYMENT table update query for cancellation");
                paymentStatement.setString(1, "Cancelled");
                paymentStatement.setString(2, bookingId);

                LOGGER.info("Executing BOOKING table update query");
                int bookingRowsAffected = bookingStatement.executeUpdate();

                LOGGER.info("Executing PAYMENT table update query");
                int paymentRowsAffected = paymentStatement.executeUpdate();

                if (bookingRowsAffected > 0 && paymentRowsAffected > 0) {
                    LOGGER.info("Booking cancellation successful. Committing transaction");
                    connection.commit();
                    LOGGER.info("Transaction committed successfully");
                    return true;
                } else {
                    LOGGER.warning("Booking cancellation failed. Rolling back transaction");
                    connection.rollback();
                    return false;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error cancelling booking in the database", e);
            if (connection != null) {
                try {
                    LOGGER.warning("Rolling back transaction due to error");
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Error rolling back transaction", ex);
                }
            }
            throw e;
        } finally {
            if (connection != null) {
                try {
                    LOGGER.info("Closing database connection");
                    connection.close();
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing database connection", e);
                }
            }
        }
    }

    public boolean submitPayment(String paymentId, String paymentType, String paymentStatus, String paymentDate,
            String invoiceNumber, String proofOfPayment)
            throws SQLException, ClassNotFoundException {
        LOGGER.info("Starting submitPayment method");
        Connection connection = null;
        try {
            LOGGER.info("Attempting to submit payment for payment ID: " + paymentId);
            connection = DBConnection.getConnection();
            connection.setAutoCommit(false);
            LOGGER.info("Database connection established and auto-commit set to false");

            String paymentQuery = "UPDATE payment SET paymentType = ?, paymentStatus = ?, paymentDate = ?, invoiceNumber = ?, proofOfPayment = ? WHERE paymentID = ?";

            try (PreparedStatement paymentStatement = connection.prepareStatement(paymentQuery)) {
                LOGGER.info("Preparing PAYMENT table update query");
                paymentStatement.setString(1, paymentType);
                paymentStatement.setString(2, paymentStatus);
                paymentStatement.setString(3, paymentDate);
                paymentStatement.setString(4, invoiceNumber);
                paymentStatement.setString(5, proofOfPayment);
                paymentStatement.setString(6, paymentId);

                LOGGER.info("Executing PAYMENT table update query");
                int paymentRowsAffected = paymentStatement.executeUpdate();

                if (paymentRowsAffected > 0) {
                    LOGGER.info("PAYMENT table update successful. Committing transaction");
                    connection.commit();
                    LOGGER.info("Transaction committed successfully");
                    return true;
                } else {
                    LOGGER.warning("PAYMENT table update failed. Rolling back transaction");
                    connection.rollback();
                    return false;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error submitting payment to the database", e);
            if (connection != null) {
                try {
                    LOGGER.warning("Rolling back transaction due to error");
                    connection.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Error rolling back transaction", ex);
                }
            }
            throw e;
        } finally {
            if (connection != null) {
                try {
                    LOGGER.info("Closing database connection");
                    connection.close();
                } catch (SQLException e) {
                    LOGGER.log(Level.SEVERE, "Error closing database connection", e);
                }
            }
        }
    }

    // Get all individual booked dates for a specific vehicle
    public List<LocalDate> getBookedDatesForVehicle(int vehicleId) throws ClassNotFoundException, SQLException {
        List<LocalDate> bookedDates = new ArrayList<>();
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;
        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");

        try {
            connection = DBConnection.getConnection();
            preparedStatement = connection.prepareStatement(
                    "SELECT b.startDate, b.endDate FROM Booking b "
                    + "JOIN bookingvehicle vb ON b.bookingID = vb.bookingID "
                    + "WHERE vb.vehicleID = ? AND b.bookingStatus != 'Cancelled'");
            preparedStatement.setInt(1, vehicleId);
            logger.log(Level.INFO, "Executing SQL query: {0}", preparedStatement.toString());
            resultSet = preparedStatement.executeQuery();

            while (resultSet.next()) {
                String startDateStr = resultSet.getString("startDate");
                String endDateStr = resultSet.getString("endDate");

                if (startDateStr != null && endDateStr != null) {
                    LocalDate startDate = LocalDate.parse(startDateStr, dateFormatter);
                    LocalDate endDate = LocalDate.parse(endDateStr, dateFormatter);
                    LocalDate currentDate = startDate;

                    while (!currentDate.isAfter(endDate)) {
                        bookedDates.add(currentDate);
                        currentDate = currentDate.plusDays(1);
                    }
                }
            }
            logger.log(Level.INFO, "Retrieved {0} booked dates for vehicle ID: {1}",
                    new Object[]{bookedDates.size(), vehicleId});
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
                logger.log(Level.FINE, "Database resources closed.");
            } catch (SQLException ex) {
                logger.log(Level.WARNING, "Error closing database resources", ex);
            }
        }
        return bookedDates;
    }

    public Vehicle getVehicleById(int vehicleId) throws ClassNotFoundException, SQLException {
        connection = DBConnection.getConnection();
        Vehicle vehicle = null;
        try {
            preparedStatement = connection.prepareStatement("SELECT * FROM vehicles WHERE vehicleID = ?");
            preparedStatement.setInt(1, vehicleId);
            logger.log(Level.INFO, "Executing SQL query: {0}", preparedStatement.toString());
            resultSet = preparedStatement.executeQuery();
            if (resultSet.next()) {
                vehicle = new Vehicle();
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
                logger.log(Level.INFO, "Retrieved vehicle with ID: {0}", vehicleId);
            } else {
                logger.log(Level.WARNING, "No vehicle found with ID: {0}", vehicleId);
            }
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
                logger.log(Level.FINE, "Database resources closed.");
            } catch (SQLException ex) {
                logger.log(Level.WARNING, "Error closing database resources", ex);
            }
        }
        return vehicle;
    }

    // Method to get client by id
    public Client getClientById(int clientId) throws ClassNotFoundException, SQLException {
        Client client = null;
        try {
            preparedStatement = connection.prepareStatement("SELECT * FROM clients WHERE clientID = ?");
            preparedStatement.setInt(1, clientId);
            resultSet = preparedStatement.executeQuery();
            if (resultSet.next()) {
                client = new Client();
                client.setClientID(resultSet.getString("clientID"));
                client.setName(resultSet.getString("clientName"));
                client.setEmail(resultSet.getString("clientEmail"));
                client.setPhoneNumber(resultSet.getString("clientPhoneNumber"));
                client.setAddress(resultSet.getString("clientAddress"));
            }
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
        return client;
    }

    // Method to get all booking belong to a client, return booking ArrayList
    public ArrayList<Booking> getAllBookingByClientID(String clientID) {
        ArrayList<Booking> bookingList = new ArrayList<>();
        Connection connection = null;
        PreparedStatement preparedStatement = null;
        ResultSet resultSet = null;

        try {
            // ✅ Fix: get connection from your DB utility class
            connection = DBConnection.getConnection(); // Make sure this class exists

            preparedStatement = connection.prepareStatement(
                    "SELECT * FROM Payment p JOIN Booking b ON p.bookingID = b.bookingID "
                    + "JOIN BookingVehicle bv ON b.bookingID = bv.bookingID "
                    + "WHERE b.clientID = ?");
            preparedStatement.setString(1, clientID);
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
                booking.setCreatedBy(resultSet.getString("createdBy"));
                bookingList.add(booking);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Database error while retrieving booking details: " + e.getMessage());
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
                ex.printStackTrace(); // log it properly
            }
        }
        return bookingList;
    }

}
