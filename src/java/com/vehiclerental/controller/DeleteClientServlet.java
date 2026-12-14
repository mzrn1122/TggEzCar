package com.vehiclerental.controller;

/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

import com.vehiclerental.db.AdminOperation;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 *
 * @author Naim Najmi
 */
public class DeleteClientServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(DeleteClientServlet.class.getName());
    private final AdminOperation adminOperation = new AdminOperation();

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

        // Get the client ID from the request
        String clientId = request.getParameter("clientID");
        LOGGER.log(Level.INFO, "Attempting to delete client with ID: {0}", clientId);

        // Call the deleteClient method from AdminOperation
        boolean isDeleted = adminOperation.softDeleteClientByClientID(clientId);

        // Check if the deletion was successful
        if (isDeleted) {
            LOGGER.log(Level.INFO, "Client deleted successfully - clientID: {0}", clientId);
            request.setAttribute("message", "User deleted successfully");
            request.setAttribute("messageClass", "alert-success");
        } else {
            LOGGER.log(Level.WARNING, "Failed to delete client - clientID: {0}", clientId);
            request.setAttribute("message", "Failed to delete user");
            request.setAttribute("messageClass", "alert-danger");
        }
        
        // Forward to user management page
        request.getRequestDispatcher("user-management.jsp").forward(request, response);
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
        processRequest(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Handles client deletion requests";
    }// </editor-fold>

}
