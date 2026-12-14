/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.vehiclerental.model;

/**
 * @author Mazrini
 */
public class Vehicles {

    private int vehicleID;
    private String brand;
    private String model;
    private int manufacturingYear;
    private boolean availablity;
    private String category;
    private String fuelType;
    private String transmissionType;
    private int mileage;
    private double ratePerDay;
    private String registrationNo;

    // Constructor
    public Vehicles(int vehicleID, String model, String brand, int manufacturingYear, boolean availablity,
            String category, int mileage, double ratePerDay, String registrationNo) {
        this.vehicleID = vehicleID;
        this.model = model;
        this.brand = brand;
        this.manufacturingYear = manufacturingYear;
        this.availablity = availablity;
        this.category = category;
        this.mileage = mileage;
        this.ratePerDay = ratePerDay;
        this.registrationNo = registrationNo;
    }

    // Overloaded constructor (for partial use like in listing pages)
    public Vehicles(int vehicleID, String model, String brand, double ratePerDay, boolean availablity) {
        this.vehicleID = vehicleID;
        this.model = model;
        this.brand = brand;
        this.ratePerDay = ratePerDay;
        this.availablity = availablity;
    }

    public Vehicles(String brand, String model, int manufacturingYear, boolean availablity, String category, String fuelType, String transmissionType, int mileage, double ratePerDay, String registrationNo) {
        this.brand = brand;
        this.model = model;
        this.manufacturingYear = manufacturingYear;
        this.availablity = availablity;
        this.category = category;
        this.fuelType = fuelType;
        this.transmissionType = transmissionType;
        this.mileage = mileage;
        this.ratePerDay = ratePerDay;
        this.registrationNo = registrationNo;
    }

    // Getters and Setters
    public int getVehicleID() {
        return vehicleID;
    }

    public void setVehicleID(int vehicleID) {
        this.vehicleID = vehicleID;
    }

    public String getBrand() {
        return brand;
    }

    public void setBrand(String brand) {
        this.brand = brand;
    }

    public String getModel() {
        return model;
    }

    public void setModel(String model) {
        this.model = model;
    }

    public int getManufacturingYear() {
        return manufacturingYear;
    }

    public void setManufacturingYear(int manufacturingYear) {
        this.manufacturingYear = manufacturingYear;
    }

    public boolean isAvailablity() {
        return availablity;
    }

    public void setAvailability(boolean availablity) {
        this.availablity = availablity;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getFuelType() {
        return fuelType;
    }

    public void setFuelType(String fuelType) {
        this.fuelType = fuelType;
    }

    public String getTransmissionType() {
        return transmissionType;
    }

    public void setTransmissionType(String transmissionType) {
        this.transmissionType = transmissionType;
    }

    public int getMileage() {
        return mileage;
    }

    public void setMileage(int mileage) {
        this.mileage = mileage;
    }

    public double getRatePerDay() {
        return ratePerDay;
    }

    public void setRatePerDay(double ratePerDay) {
        this.ratePerDay = ratePerDay;
    }

    public String getRegistrationNo() {
        return registrationNo;
    }

    public void setRegistrationNo(String registrationNo) {
        this.registrationNo = registrationNo;
    }
}
