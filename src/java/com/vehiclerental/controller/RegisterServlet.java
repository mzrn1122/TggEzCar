package com.vehiclerental.controller;

/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

import com.vehiclerental.db.DBOperation;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.logging.Logger;
import java.util.logging.Level;
import java.util.logging.FileHandler;
import java.util.logging.SimpleFormatter;

/**
 *
 * @author Naim Najmi
 */
public class RegisterServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(RegisterServlet.class.getName());
    DBOperation db = new DBOperation();

    public RegisterServlet() {
        try {
            // Configure file handler for logging
            FileHandler fileHandler = new FileHandler("registration.log", true);
            fileHandler.setFormatter(new SimpleFormatter());
            LOGGER.addHandler(fileHandler);
            LOGGER.setLevel(Level.ALL);
        } catch (IOException e) {
            LOGGER.log(Level.SEVERE, "Failed to initialize logger", e);
        }
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        LOGGER.log(Level.INFO, "Starting registration process");
        
        // 1. Retrieve and trim all parameters from the form
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String repeatPassword = request.getParameter("repeat-password");
        String email = request.getParameter("email");
        String fullName = request.getParameter("full-name");
        String address = request.getParameter("address");
        String phoneNumber = request.getParameter("phone-number");

        LOGGER.log(Level.INFO, "Received registration request for username: {0}", username);

        // Trim inputs to remove leading/trailing spaces
        if (username != null) {
            username = username.trim();
        }
        if (email != null) {
            email = email.trim();
        }
        if (fullName != null) {
            fullName = fullName.trim();
        }
        if (address != null) {
            address = address.trim();
        }
        if (phoneNumber != null) {
            phoneNumber = phoneNumber.trim();
        }

        // 2. Server-Side Validation
        if (username == null || username.isEmpty()
                || password == null || password.isEmpty()
                || repeatPassword == null || repeatPassword.isEmpty()
                || email == null || email.isEmpty()
                || fullName == null || fullName.isEmpty()
                || address == null || address.isEmpty()
                || phoneNumber == null || phoneNumber.isEmpty()) {

            LOGGER.log(Level.WARNING, "Validation failed: Empty fields detected for username: {0}", username);
            request.setAttribute("errorMessage", "All fields are required. Please fill in all the information.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        // 3. Check if passwords match
        if (!password.equals(repeatPassword)) {
            LOGGER.log(Level.WARNING, "Validation failed: Password mismatch for username: {0}", username);
            request.setAttribute("errorMessage", "Passwords do not match. Please try again.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        // 4. Check password strength (basic)
        if (password.length() <= 8) {
            LOGGER.log(Level.WARNING, "Validation failed: Weak password for username: {0}", username);
            request.setAttribute("errorMessage", "Password must be more than 8 characters long.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        // 5. Attempt registration via DBOperation
        boolean registrationSuccess = false;

        try {
            LOGGER.log(Level.INFO, "Attempting to register user: {0}", username);
            registrationSuccess = db.registerUser(username, password, email, fullName, address, phoneNumber);

            if (registrationSuccess) {
                LOGGER.log(Level.INFO, "User registration successful - Username: {0}, Email: {1}, Full Name: {2}", 
                    new Object[]{username, email, fullName});
                request.setAttribute("errorMessage", "Registration successful! Please login to continue.");
                request.getRequestDispatcher("index.jsp").forward(request, response);
                return;
            } else {
                LOGGER.log(Level.WARNING, "Registration failed - Duplicate user detected: {0}", username);
                request.setAttribute("errorMessage", "Username or email already exists. Please try a different one.");
                request.getRequestDispatcher("signup.jsp").forward(request, response);
                return;
            }

        } catch (SQLException sqle) {
            if ("23505".equals(sqle.getSQLState())) {
                LOGGER.log(Level.WARNING, "Registration failed - Database unique constraint violation for username: {0}", username);
                request.setAttribute("errorMessage", "Username or email already exists. Please try a different one.");
            } else {
                LOGGER.log(Level.SEVERE, "SQL Error during registration - Username: {0}, Error: {1}", 
                    new Object[]{username, sqle.getMessage()});
                request.setAttribute("errorMessage", "An error occurred during registration. Please try again later.");
            }
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error during registration - Username: {0}, Error: {1}", 
                new Object[]{username, e.getMessage()});
            request.setAttribute("errorMessage", "An unexpected error occurred. Please try again later.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        LOGGER.log(Level.INFO, "Received GET request for registration");
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        LOGGER.log(Level.INFO, "Received POST request for registration");
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Registration Servlet";
    }
}
