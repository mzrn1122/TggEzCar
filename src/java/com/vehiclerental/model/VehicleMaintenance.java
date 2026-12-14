/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.vehiclerental.model;

import java.util.Date;

/**
 * @author Mazrini
 */
public class VehicleMaintenance {

    private int maintenanceID;
    private int vehicleID;
    private Date maintenanceDate;
    private String maintenanceDescription;
    private double maintenanceCost;
    private String maintenanceStatus;

    public VehicleMaintenance(int maintenanceID, int vehicleID, Date maintenanceDate, String maintenanceDescription, double maintenanceCost, String status) {
        this.maintenanceID = maintenanceID;
        this.vehicleID = vehicleID;
        this.maintenanceDate = maintenanceDate;
        this.maintenanceDescription = maintenanceDescription;
        this.maintenanceCost = maintenanceCost;
        this.maintenanceStatus = status;
    }

    public int getMaintenanceID() {
        return maintenanceID;
    }

    public int getVehicleID() {
        return vehicleID;
    }

    public Date getMaintenanceDate() {
        return maintenanceDate;
    }

    public String getMaintenanceDescription() {
        return maintenanceDescription;
    }

    public double getMaintenanceCost() {
        return maintenanceCost;
    }

    public String getMaintenanceStatus() {
        return maintenanceStatus;
    }

    public void setMaintenanceID(int maintenanceID) {
        this.maintenanceID = maintenanceID;
    }

    public void setVehicleID(int vehicleID) {
        this.vehicleID = vehicleID;
    }

    public void setMaintenanceDate(Date maintenanceDate) {
        this.maintenanceDate = maintenanceDate;
    }

    public void setMaintenanceDescription(String maintenanceDescription) {
        this.maintenanceDescription = maintenanceDescription;
    }

    public void setMaintenanceCost(double maintenanceCost) {
        this.maintenanceCost = maintenanceCost;
    }

    public void setMaintenanceStatus(String status) {
        this.maintenanceStatus = maintenanceStatus;
    }

}
