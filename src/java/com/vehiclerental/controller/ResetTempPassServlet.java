package com.vehiclerental.controller;

/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

import java.io.IOException;
import java.io.PrintWriter;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.vehiclerental.db.DBOperation;
import com.vehiclerental.db.User;
import java.security.NoSuchAlgorithmException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 *
 * @author Naim Najmi
 */
public class ResetTempPassServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(ResetTempPassServlet.class.getName());
    User user = new User();
    DBOperation db = new DBOperation();

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, NoSuchAlgorithmException {

        // Get attribute from reset form
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        LOGGER.info("New password: " + newPassword);
        LOGGER.info("Confirm password: " + confirmPassword);
                
        // Get user object from session
        user = (User) request.getSession().getAttribute("user");
        
        if (user == null) {
            LOGGER.warning("No user found in session");
            request.setAttribute("errorMessage", "Session expired. Please login again.");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }
        
        LOGGER.info("Processing password reset request for user ID: " + user.getUserID());

        // Validate password is not empty
        if (newPassword == null || newPassword.trim().isEmpty()) {
            LOGGER.warning("Empty password provided for user ID: " + user.getUserID());
            request.setAttribute("errorMessage", "Password cannot be empty.");
            request.getRequestDispatcher("reset-temp-password.jsp").forward(request, response);
            return;
        }

        // Check password strength
        if (newPassword.length() <= 8) {
            LOGGER.warning("Weak password provided for user ID: " + user.getUserID());
            request.setAttribute("errorMessage", "Password must be more than 8 characters long.");
            request.getRequestDispatcher("reset-temp-password.jsp").forward(request, response);
            return;
        }

        // Check if new password and confirm password match
        if (!newPassword.equals(confirmPassword)) {
            LOGGER.warning("Password mismatch for user ID: " + user.getUserID());
            request.setAttribute("errorMessage", "Passwords do not match. Please try again.");
            request.getRequestDispatcher("reset-temp-password.jsp").forward(request, response);
            return;
        }

        try {
            // Update user password
            if (db.resetTemporaryPassword(user.getUserID(), newPassword)) {
                LOGGER.info("Password reset successful for user ID: " + user.getUserID());
                // Set success message
                request.setAttribute("error", "Password has been reset successfully. Please login with your new password.");

                // Redirect based on user role
                if ("Administrator".equals(user.getRole())) {
                    LOGGER.info("Redirecting admin to dashboard.jsp");
                    response.sendRedirect("dashboard.jsp");
                } else {
                    LOGGER.info("Redirecting client to landingpage.jsp");
                    response.sendRedirect("landingpage.jsp");
                }
            } else {
                LOGGER.warning("Password reset failed for user ID: " + user.getUserID());
                request.setAttribute("errorMessage", "Failed to reset password. Please try again.");
                request.getRequestDispatcher("reset-temp-password.jsp").forward(request, response);
            }
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error during password reset for user ID: " + user.getUserID(), e);
            request.setAttribute("errorMessage", "An unexpected error occurred. Please try again later.");
            request.getRequestDispatcher("reset-temp-password.jsp").forward(request, response);
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            processRequest(request, response);
        } catch (NoSuchAlgorithmException ex) {
            LOGGER.log(Level.SEVERE, "Error processing GET request", ex);
        }
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            processRequest(request, response);
        } catch (NoSuchAlgorithmException ex) {
            LOGGER.log(Level.SEVERE, "Error processing POST request", ex);
        }
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
