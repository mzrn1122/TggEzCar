package com.vehiclerental.controller;

/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

import com.vehiclerental.db.DBOperation;
import com.vehiclerental.db.Admin;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.logging.Logger;
import java.util.logging.Level;

/**
 *
 * @author Naim Najmi
 */
public class UpdatePaymentStatusServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(UpdatePaymentStatusServlet.class.getName());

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
            throws ServletException, IOException {
        
        LOGGER.log(Level.INFO, "=== Starting payment status update process ===");
        LOGGER.log(Level.FINE, "Request method: {0}", request.getMethod());
        LOGGER.log(Level.FINE, "Request URI: {0}", request.getRequestURI());
        
        // Get session and check if admin is logged in
        HttpSession session = request.getSession(false);
        if (session == null) {
            LOGGER.log(Level.WARNING, "No session found");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        Admin admin = (Admin) session.getAttribute("admin");
        if (admin == null) {
            LOGGER.log(Level.WARNING, "No admin found in session");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String adminId = admin.getAdminID();
        if (adminId == null || adminId.trim().isEmpty()) {
            LOGGER.log(Level.WARNING, "Admin ID is null or empty");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String paymentId = request.getParameter("paymentId");
        String paymentStatus = request.getParameter("paymentStatus");
        
        LOGGER.log(Level.FINE, "Received parameters - paymentId: {0}, paymentStatus: {1}", 
                new Object[]{paymentId, paymentStatus});
        
        // Validate input parameters
        if (paymentId == null || paymentId.trim().isEmpty() ||
            paymentStatus == null || paymentStatus.trim().isEmpty()) {
            LOGGER.log(Level.WARNING, "Invalid parameters received - paymentId: {0}, status: {1}", 
                    new Object[]{paymentId, paymentStatus});
            response.sendRedirect(request.getContextPath() + "/adminPayments.jsp?error=Invalid parameters");
            return;
        }

        LOGGER.log(Level.INFO, "Attempting to update payment {0} to status {1} by admin {2}", 
                new Object[]{paymentId, paymentStatus, adminId});

        try {
            DBOperation databaseCRUD = new DBOperation();
            LOGGER.log(Level.FINE, "DBOperation instance created");
            
            boolean success = databaseCRUD.updatePaymentStatus(paymentId, paymentStatus, adminId);
            LOGGER.log(Level.FINE, "Database operation completed with success: {0}", success);

            if (success) {
                LOGGER.log(Level.INFO, "Payment status update successful for paymentId: {0}", paymentId);
                response.sendRedirect(request.getContextPath() + "/adminPayments.jsp?success=true");
            } else {
                LOGGER.log(Level.WARNING, "Payment status update failed - No rows affected for paymentId: {0}", paymentId);
                response.sendRedirect(request.getContextPath() + "/adminPayments.jsp?error=Update failed");
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/adminPayments.jsp?error=" + e.getMessage());
        }
        
        LOGGER.log(Level.INFO, "=== Payment status update process completed ===");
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
        LOGGER.log(Level.INFO, "=== Handling GET request ===");
        processRequest(request, response);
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
        LOGGER.log(Level.INFO, "=== Handling POST request ===");
        processRequest(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Servlet for updating payment status";
    }// </editor-fold>

}
