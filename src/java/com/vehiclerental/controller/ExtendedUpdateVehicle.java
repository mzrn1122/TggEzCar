/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.vehiclerental.controller;

import com.vehiclerental.db.DBConnection;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.IOException;
import java.io.File;
import java.sql.*;
import java.util.logging.Logger;
import java.util.logging.Level;

/**
 * @author Mazrini
 */
public class ExtendedUpdateVehicle extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(ExtendedUpdateVehicle.class.getName());
    private static final String UPLOAD_DIRECTORY = "images/vehicles/"; // Relative path for storage

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        LOGGER.log(Level.INFO, "Processing extended vehicle update request at {0}", new java.util.Date().toString());

        // Get vehicle details from form
        int vehicleID = Integer.parseInt(request.getParameter("vehicleID"));
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        int year = Integer.parseInt(request.getParameter("manufacturingYear"));
        boolean availability = request.getParameter("availability").equals("1");
        String category = request.getParameter("category");
        int mileage = Integer.parseInt(request.getParameter("mileage"));
        double ratePerDay = Double.parseDouble(request.getParameter("ratePerDay"));
        String registrationNo = request.getParameter("registrationNo");
        String currentImagePath = request.getParameter("currentImagePath");
        String fuelType = request.getParameter("fuelType");
        String transmissionType = request.getParameter("transmission");

        String vehicleImagePath = null;
        Part vehicleImagePart = null;
        try {
            vehicleImagePart = request.getPart("vehicleImage");
        } catch (ServletException e) {
            LOGGER.log(Level.WARNING, "Error retrieving vehicle image part: {0}", e.getMessage());
        }

        if (vehicleImagePart != null && vehicleImagePart.getSize() > 0) {
            String originalFileName = vehicleImagePart.getSubmittedFileName();
            String extension = "";
            if (originalFileName != null && originalFileName.contains(".")) {
                extension = originalFileName.substring(originalFileName.lastIndexOf("."));
            }

            String baseUploadPath = getServletContext().getRealPath("/");
            if (baseUploadPath == null) {
                baseUploadPath = System.getProperty("upload.path", System.getProperty("user.home") + "/app/uploads/");
                LOGGER.log(Level.WARNING, "ServletContext.getRealPath() returned null, using fallback path: {0}", baseUploadPath);
            }
            String uploadPath = baseUploadPath + UPLOAD_DIRECTORY;
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                boolean dirCreated = uploadDir.mkdirs();
                if (dirCreated) {
                    LOGGER.log(Level.INFO, "Created upload directory: {0}", uploadPath);
                } else {
                    LOGGER.log(Level.SEVERE, "Failed to create upload directory: {0}. Check permissions.", uploadPath);
                    throw new IOException("Unable to create upload directory: " + uploadPath);
                }
            }

            if (!uploadDir.canWrite()) {
                LOGGER.log(Level.SEVERE, "Upload directory is not writable: {0}. Check permissions.", uploadPath);
                throw new IOException("Upload directory is not writable: " + uploadPath);
            }

            String randomFileName;
            File uploadFile;
            do {
                randomFileName = System.currentTimeMillis() + "_" + Math.round(Math.random() * 1000) + extension;
                uploadFile = new File(uploadPath + randomFileName);
            } while (uploadFile.exists());

            vehicleImagePath = UPLOAD_DIRECTORY + randomFileName;
            try {
                vehicleImagePart.write(uploadFile.getAbsolutePath());
                LOGGER.log(Level.INFO, "Vehicle image uploaded successfully to: {0}", uploadFile.getAbsolutePath());

                // Delete old image if it exists and is not the default image
                if (currentImagePath != null && !currentImagePath.isEmpty() && !currentImagePath.equals("/images/vehicles/default_vehicle.jpg")) {
                    File oldImage = new File(baseUploadPath + currentImagePath);
                    if (oldImage.exists()) {
                        oldImage.delete();
                        LOGGER.log(Level.INFO, "Deleted old vehicle image: {0}", currentImagePath);
                    }
                }
            } catch (IOException e) {
                LOGGER.log(Level.SEVERE, "Error writing vehicle image to disk: {0}", e.getMessage());
                vehicleImagePath = currentImagePath; // Keep the old image path if upload fails
            }
        } else {
            LOGGER.log(Level.INFO, "No new vehicle image uploaded or file is empty.");
            vehicleImagePath = currentImagePath; // Keep the existing image path
        }

        LOGGER.log(Level.INFO, "Updating vehicle ID: {0} with new details and image path: {1}",
                new Object[]{vehicleID, vehicleImagePath});

        try (Connection conn = DBConnection.getConnection()) {
            String sql = "UPDATE vehicles SET brand=?, model=?, manufacturingYear=?, availability=?, category=?, fuelType=?, transmissionType=?, mileage=?, ratePerDay=?, registrationNo=?, vehicleImagePath=? WHERE vehicleID=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, brand);
            ps.setString(2, model);
            ps.setInt(3, year);
            ps.setBoolean(4, availability);
            ps.setString(5, category);
            ps.setString(6, fuelType);
            ps.setString(7, transmissionType);
            ps.setInt(8, mileage);
            ps.setDouble(9, ratePerDay);
            ps.setString(10, registrationNo);
            ps.setString(11, vehicleImagePath);
            ps.setInt(12, vehicleID);

            ps.executeUpdate();
            response.sendRedirect("vehicleManagement.jsp?message=Vehicle+updated+successfully&type=success");
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating vehicle: {0}", e.getMessage());
            request.setAttribute("error", "An error occurred while updating the vehicle.");
            request.getRequestDispatcher("editVehicle.jsp?id=" + vehicleID).forward(request, response);
        }
    }
}
