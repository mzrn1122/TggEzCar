package com.vehiclerental.db;

import com.vehiclerental.model.*;
import com.vehiclerental.db.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.stream.Collectors;
import java.time.temporal.ChronoUnit;
import java.time.DayOfWeek;
import java.time.format.DateTimeParseException;

/**
 * Handles the business logic for generating reports.
 */
public class Report {

    private static final Logger LOGGER = Logger.getLogger(Report.class.getName());

    /**
     * Represents the result of a report generation.
     */
    public static class ReportResult {
        private final String reportTitle;
        private final Map<String, String> headers;
        private final List<Map<String, Object>> results;
        private final Map<String, Object> summaryStats;
        private final List<String> conclusions;

        public ReportResult(String reportTitle, Map<String, String> headers, List<Map<String, Object>> results,
                          Map<String, Object> summaryStats, List<String> conclusions) {
            this.reportTitle = reportTitle;
            this.headers = headers;
            this.results = results;
            this.summaryStats = summaryStats;
            this.conclusions = conclusions;
        }

        public String getReportTitle() {
            return reportTitle;
        }

        public Map<String, String> getHeaders() {
            return headers;
        }

        public List<Map<String, Object>> getResults() {
            return results;
        }

        public Map<String, Object> getSummaryStats() {
            return summaryStats;
        }

        public List<String> getConclusions() {
            return conclusions;
        }
    }

    /**
     * Calculates summary statistics and conclusions for a report.
     */
    private Map<String, Object> calculateSummaryStats(String reportCategory, String reportType, List<Map<String, Object>> results) {
        Map<String, Object> stats = new HashMap<>();
        
        if (results.isEmpty()) {
            stats.put("hasData", false);
            return stats;
        }
        
        stats.put("hasData", true);
        stats.put("totalRecords", results.size());

        switch (reportCategory) {
            case "user":
                switch (reportType) {
                    case "detailed_registrations":
                        // User role distribution
                        Map<String, Long> userRoleDistribution = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> (String) row.get("role"),
                                Collectors.counting()
                            ));
                        stats.put("userRoleDistribution", userRoleDistribution);

                        // Newest and oldest registration dates
                        LocalDate newestRegistrationDate = results.stream()
                            .map(row -> {
                                Object dateObj = row.get("createdAt");
                                if (dateObj instanceof java.sql.Timestamp) {
                                    return ((java.sql.Timestamp) dateObj).toLocalDateTime().toLocalDate();
                                } else if (dateObj instanceof String) {
                                    try {
                                        return LocalDate.parse((String) dateObj, DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.S"));
                                    } catch (DateTimeParseException e) {
                                        LOGGER.log(Level.WARNING, "Failed to parse createdAt date string: {0}", dateObj);
                                    }
                                }
                                return null;
                            })
                            .filter(java.util.Objects::nonNull)
                            .max(LocalDate::compareTo)
                            .orElse(null);
                        
                        LocalDate oldestRegistrationDate = results.stream()
                            .map(row -> {
                                Object dateObj = row.get("createdAt");
                                if (dateObj instanceof java.sql.Timestamp) {
                                    return ((java.sql.Timestamp) dateObj).toLocalDateTime().toLocalDate();
                                } else if (dateObj instanceof String) {
                                    try {
                                        return LocalDate.parse((String) dateObj, DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.S"));
                                    } catch (DateTimeParseException e) {
                                        LOGGER.log(Level.WARNING, "Failed to parse createdAt date string: {0}", dateObj);
                                    }
                                }
                                return null;
                            })
                            .filter(java.util.Objects::nonNull)
                            .min(LocalDate::compareTo)
                            .orElse(null);

                        stats.put("newestRegistrationDate", newestRegistrationDate != null ? newestRegistrationDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "N/A");
                        stats.put("oldestRegistrationDate", oldestRegistrationDate != null ? oldestRegistrationDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "N/A");
                        break;
                    case "summary":
                        // Total users (sum of userCount)
                        long totalUsers = results.stream()
                            .mapToLong(row -> {
                                Object userCountObj = row.get("userCount");
                                if (userCountObj instanceof Number) {
                                    return ((Number) userCountObj).longValue();
                                }
                                return 0L;
                            })
                            .sum();
                        stats.put("totalUsers", totalUsers);

                        // Most populous role
                        String mostPopulousRole = results.stream()
                            .max(java.util.Comparator.comparingLong(row -> {
                                Object userCountObj = row.get("userCount");
                                if (userCountObj instanceof Number) {
                                    return ((Number) userCountObj).longValue();
                                }
                                return 0L;
                            }))
                            .map(row -> (String) row.get("role"))
                            .orElse("N/A");
                        stats.put("mostPopulousRole", mostPopulousRole);
                        break;
                }
                break;
            case "vehicle":
                switch (reportType) {
                    case "vehicle_list":
                        // Calculate availability percentages
                        long availableCount = results.stream()
                            .filter(row -> "Available".equals(row.get("availability")))
                            .count();
                        double availabilityPercentage = (double) availableCount / results.size() * 100;
                        stats.put("availablePercentage", String.format("%.2f%%", availabilityPercentage));
                        
                        // Find most and least common categories
                        Map<String, Long> categoryCounts = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> (String) row.get("category"),
                                Collectors.counting()
                            ));
                        String mostCommonCategory = categoryCounts.entrySet().stream()
                            .max(Map.Entry.comparingByValue())
                            .map(Map.Entry::getKey)
                            .orElse("N/A");
                        String leastCommonCategory = categoryCounts.entrySet().stream()
                            .min(Map.Entry.comparingByValue())
                            .map(Map.Entry::getKey)
                            .orElse("N/A");
                        stats.put("mostCommonCategory", mostCommonCategory);
                        stats.put("leastCommonCategory", leastCommonCategory);
                        
                        // Calculate average rate per day by category
                        Map<String, Double> avgRatesByCategory = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> (String) row.get("category"),
                                Collectors.averagingDouble(row -> {
                                    Object ratePerDayObj = row.get("ratePerDay");
                                    if (ratePerDayObj == null) {
                                        return 0.0;
                                    }
                                    if (!(ratePerDayObj instanceof Number)) {
                                        LOGGER.log(Level.WARNING, "Expected 'ratePerDay' to be a Number, but found: {0}", ratePerDayObj.getClass().getName());
                                        return 0.0;
                                    }
                                    return ((Number) ratePerDayObj).doubleValue();
                                })
                            ));
                        stats.put("avgRatesByCategory", avgRatesByCategory);
                        
                        // Find newest and oldest vehicles
                        int currentYear = LocalDate.now().getYear();
                        Map<String, Integer> vehicleAges = results.stream()
                            .collect(Collectors.toMap(
                                row -> (String) row.get("model"),
                                row -> {
                                    Object manufacturingYearObj = row.get("manufacturingYear");
                                    if (manufacturingYearObj == null) {
                                        return currentYear; // Default to current year if null
                                    }
                                    if (!(manufacturingYearObj instanceof Number)) {
                                        LOGGER.log(Level.WARNING, "Expected 'manufacturingYear' to be a Number, but found: {0}", manufacturingYearObj.getClass().getName());
                                        return currentYear;
                                    }
                                    return currentYear - ((Number) manufacturingYearObj).intValue();
                                }
                            ));
                        String newestVehicle = vehicleAges.entrySet().stream()
                            .min(Map.Entry.comparingByValue())
                            .map(Map.Entry::getKey)
                            .orElse("N/A");
                        String oldestVehicle = vehicleAges.entrySet().stream()
                            .max(Map.Entry.comparingByValue())
                            .map(Map.Entry::getKey)
                            .orElse("N/A");
                        stats.put("newestVehicle", newestVehicle);
                        stats.put("oldestVehicle", oldestVehicle);
                        break;

                    case "availability_summary":
                        // Calculate total available and unavailable vehicles
                        long totalAvailable = results.stream()
                            .filter(row -> "Available".equals(row.get("availability")))
                            .count();
                        long totalUnavailable = results.stream()
                            .filter(row -> "Not Available".equals(row.get("availability")))
                            .count();
                        
                        stats.put("totalAvailableVehicles", totalAvailable);
                        stats.put("totalUnavailableVehicles", totalUnavailable);

                        // Calculate percentage of available and unavailable vehicles
                        double totalVehicles = results.size();
                        if (totalVehicles > 0) {
                            stats.put("percentageAvailable", String.format("%.2f%%", (totalAvailable / totalVehicles) * 100));
                            stats.put("percentageUnavailable", String.format("%.2f%%", (totalUnavailable / totalVehicles) * 100));
                        }
                        break;

                    case "usage_summary":
                        // Calculate average bookings per vehicle
                        double avgBookingsPerVehicle = results.stream()
                            .mapToDouble(row -> {
                                Object bookingCountObj = row.get("bookingCount");
                                if (bookingCountObj instanceof Number) {
                                    return ((Number) bookingCountObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .average()
                            .orElse(0.0);
                        stats.put("averageBookingsPerVehicle", String.format("%.2f", avgBookingsPerVehicle));

                        // Find vehicle with most and least bookings
                        String mostBookedVehicle = results.stream()
                            .max(java.util.Comparator.comparingLong(row -> {
                                Object bookingCountObj = row.get("bookingCount");
                                if (bookingCountObj instanceof Number) {
                                    return ((Number) bookingCountObj).longValue();
                                }
                                return 0L;
                            }))
                            .map(row -> (String) row.get("model") + " (ID: " + row.get("vehicleID") + ")")
                            .orElse("N/A");
                        String leastBookedVehicle = results.stream()
                            .min(java.util.Comparator.comparingLong(row -> {
                                Object bookingCountObj = row.get("bookingCount");
                                if (bookingCountObj instanceof Number) {
                                    return ((Number) bookingCountObj).longValue();
                                }
                                return 0L;
                            }))
                            .map(row -> (String) row.get("model") + " (ID: " + row.get("vehicleID") + ")")
                            .orElse("N/A");
                        stats.put("mostBookedVehicle", mostBookedVehicle);
                        stats.put("leastBookedVehicle", leastBookedVehicle);
                        break;

                    case "mileage_report":
                        // Calculate average mileage
                        double avgMileage = results.stream()
                            .mapToDouble(row -> {
                                Object mileageObj = row.get("mileage");
                                if (mileageObj instanceof Number) {
                                    return ((Number) mileageObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .average()
                            .orElse(0.0);
                        stats.put("averageMileage", String.format("%.2f km", avgMileage));

                        // Find vehicle with highest and lowest mileage
                        String highestMileageVehicle = results.stream()
                            .max(java.util.Comparator.comparingDouble(row -> {
                                Object mileageObj = row.get("mileage");
                                if (mileageObj instanceof Number) {
                                    return ((Number) mileageObj).doubleValue();
                                }
                                return 0.0;
                            }))
                            .map(row -> (String) row.get("model") + " (ID: " + row.get("vehicleID") + ")")
                            .orElse("N/A");
                        String lowestMileageVehicle = results.stream()
                            .min(java.util.Comparator.comparingDouble(row -> {
                                Object mileageObj = row.get("mileage");
                                if (mileageObj instanceof Number) {
                                    return ((Number) mileageObj).doubleValue();
                                }
                                return 0.0;
                            }))
                            .map(row -> (String) row.get("model") + " (ID: " + row.get("vehicleID") + ")")
                            .orElse("N/A");
                        stats.put("highestMileageVehicle", highestMileageVehicle);
                        stats.put("lowestMileageVehicle", lowestMileageVehicle);
                        break;

                    case "rental_performance":
                        // Find best and worst performing vehicles
                        Map<String, Double> vehicleRevenue = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> (String) row.get("model"),
                                Collectors.summingDouble(row -> {
                                    Object totalRevenueObj = row.get("totalRevenue");
                                    if (totalRevenueObj == null) {
                                        return 0.0;
                                    }
                                    if (!(totalRevenueObj instanceof Number)) {
                                        LOGGER.log(Level.WARNING, "Expected 'totalRevenue' to be a Number, but found: {0}", totalRevenueObj.getClass().getName());
                                        return 0.0;
                                    }
                                    return ((Number) totalRevenueObj).doubleValue();
                                })
                            ));
                        String bestPerformingVehicle = vehicleRevenue.entrySet().stream()
                            .max(Map.Entry.comparingByValue())
                            .map(Map.Entry::getKey)
                            .orElse("N/A");
                        String worstPerformingVehicle = vehicleRevenue.entrySet().stream()
                            .min(Map.Entry.comparingByValue())
                            .map(Map.Entry::getKey)
                            .orElse("N/A");
                        stats.put("bestPerformingVehicle", bestPerformingVehicle);
                        stats.put("worstPerformingVehicle", worstPerformingVehicle);
                        
                        // Calculate revenue per booking
                        Map<String, Double> revenuePerBooking = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> (String) row.get("model"),
                                Collectors.averagingDouble(row -> {
                                    Object totalRevenueObj = row.get("totalRevenue");
                                    Object bookingCountObj = row.get("bookingCount");
                                    
                                    double totalRevenue = 0.0;
                                    if (totalRevenueObj instanceof Number) {
                                        totalRevenue = ((Number) totalRevenueObj).doubleValue();
                                    } else if (totalRevenueObj != null) {
                                        LOGGER.log(Level.WARNING, "Expected 'totalRevenue' to be a Number, but found: {0}", totalRevenueObj.getClass().getName());
                                    }
                                    
                                    double bookingCount = 0.0;
                                    if (bookingCountObj instanceof Number) {
                                        bookingCount = ((Number) bookingCountObj).doubleValue();
                                    } else if (bookingCountObj != null) {
                                        LOGGER.log(Level.WARNING, "Expected 'bookingCount' to be a Number, but found: {0}", bookingCountObj.getClass().getName());
                                    }
                                    
                                    return (bookingCount > 0) ? (totalRevenue / bookingCount) : 0.0;
                                })
                            ));
                        stats.put("revenuePerBooking", revenuePerBooking);
                        break;
                }
                break;

            case "booking":
                switch (reportType) {
                    case "detailed_bookings":
                        // Calculate booking status distribution
                        Map<String, Long> statusCounts = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object bookingStatusObj = row.get("bookingStatus");
                                    return (bookingStatusObj != null) ? bookingStatusObj.toString() : "Unknown";
                                },
                                Collectors.counting()
                            ));
                        stats.put("statusDistribution", statusCounts);
                        
                        // Calculate average booking duration and cost
                        double avgDuration = results.stream()
                            .mapToDouble(row -> {
                                Object startDateObj = row.get("startDate");
                                Object endDateObj = row.get("endDate");
                                LocalDate start = null, end = null;
                                
                                if (startDateObj instanceof java.sql.Date) {
                                    start = ((java.sql.Date) startDateObj).toLocalDate();
                                } else if (startDateObj instanceof String) {
                                    try { start = LocalDate.parse((String) startDateObj); } catch (DateTimeParseException e) { LOGGER.log(Level.WARNING, "Failed to parse startDate: {0}", startDateObj); } // Safer parsing
                                }
                                
                                if (endDateObj instanceof java.sql.Date) {
                                    end = ((java.sql.Date) endDateObj).toLocalDate();
                                } else if (endDateObj instanceof String) {
                                    try { end = LocalDate.parse((String) endDateObj); } catch (DateTimeParseException e) { LOGGER.log(Level.WARNING, "Failed to parse endDate: {0}", endDateObj); } // Safer parsing
                                }
                                
                                if (start != null && end != null) {
                                    return ChronoUnit.DAYS.between(start, end);
                                } else {
                                    return 0.0;
                                }
                            })
                            .average()
                            .orElse(0.0);
                        double avgCost = results.stream()
                            .mapToDouble(row -> {
                                Object totalCostObj = row.get("totalCost");
                                if (totalCostObj == null) {
                                    return 0.0;
                                }
                                if (!(totalCostObj instanceof Number)) {
                                    LOGGER.log(Level.WARNING, "Expected 'totalCost' to be a Number, but found: {0}", totalCostObj.getClass().getName());
                                    return 0.0;
                                }
                                return ((Number) totalCostObj).doubleValue();
                            })
                            .average()
                            .orElse(0.0);
                        stats.put("averageBookingDuration", String.format("%.1f days", avgDuration));
                        stats.put("averageBookingCost", String.format("RM%.2f", avgCost));
                        
                        // Calculate booking patterns
                        Map<DayOfWeek, Long> bookingsByDay = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object dateObj = row.get("startDate");
                                    if (dateObj instanceof java.sql.Date) {
                                        return ((java.sql.Date) dateObj).toLocalDate().getDayOfWeek();
                                    } else if (dateObj instanceof String) {
                                        try { return LocalDate.parse((String) dateObj).getDayOfWeek(); } catch (DateTimeParseException e) { LOGGER.log(Level.WARNING, "Failed to parse startDate for day of week: {0}", dateObj); }
                                    }
                                    return null;
                                },
                                Collectors.counting()
                            ));
                        stats.put("bookingsByDay", bookingsByDay);
                        break;

                    case "booking_summary":
                        // Calculate total bookings by status
                        Map<String, Long> bookingStatusSummary = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> { Object statusObj = row.get("bookingStatus"); return (statusObj != null) ? statusObj.toString() : "Unknown"; },
                                Collectors.counting()
                            ));
                        stats.put("bookingStatusSummary", bookingStatusSummary);

                        // Calculate total number of bookings
                        long totalBookings = results.stream()
                            .mapToLong(row -> {
                                Object bookingCountObj = row.get("bookingCount");
                                if (bookingCountObj instanceof Number) {
                                    return ((Number) bookingCountObj).longValue();
                                }
                                return 0L;
                            })
                            .sum();
                        stats.put("totalBookingCount", totalBookings);

                        // Calculate total revenue for summarized bookings (if applicable, assuming `totalCost` exists in `results`)
                        double totalRevenueSummary = results.stream()
                            .mapToDouble(row -> {
                                Object totalCostObj = row.get("totalCost");
                                if (totalCostObj instanceof Number) {
                                    return ((Number) totalCostObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .sum();
                        stats.put("totalRevenueForBookings", String.format("RM%.2f", totalRevenueSummary));
                        break;

                    case "bookings_by_client":
                        // Calculate average bookings per client
                        double avgBookingsPerClient = results.stream()
                            .mapToDouble(row -> {
                                Object bookingCountObj = row.get("bookingCount");
                                if (bookingCountObj instanceof Number) {
                                    return ((Number) bookingCountObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .average()
                            .orElse(0.0);
                        stats.put("averageBookingsPerClient", String.format("%.2f", avgBookingsPerClient));

                        // Calculate average total spent per client
                        double avgSpentPerClient = results.stream()
                            .mapToDouble(row -> {
                                Object totalSpentObj = row.get("totalSpent");
                                if (totalSpentObj instanceof Number) {
                                    return ((Number) totalSpentObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .average()
                            .orElse(0.0);
                        stats.put("averageSpentPerClient", String.format("RM%.2f", avgSpentPerClient));

                        // Find client with most bookings
                        String clientWithMostBookings = results.stream()
                            .max(java.util.Comparator.comparingLong(row -> {
                                Object bookingCountObj = row.get("bookingCount");
                                if (bookingCountObj instanceof Number) {
                                    return ((Number) bookingCountObj).longValue();
                                }
                                return 0L;
                            }))
                            .map(row -> (String) row.get("clientName") + " (ID: " + row.get("clientID") + ")")
                            .orElse("N/A");
                        stats.put("clientWithMostBookings", clientWithMostBookings);

                        // Find client with highest total spent
                        String clientWithHighestSpent = results.stream()
                            .max(java.util.Comparator.comparingDouble(row -> {
                                Object totalSpentObj = row.get("totalSpent");
                                if (totalSpentObj instanceof Number) {
                                    return ((Number) totalSpentObj).doubleValue();
                                }
                                return 0.0;
                            }))
                            .map(row -> (String) row.get("clientName") + " (ID: " + row.get("clientID") + ")")
                            .orElse("N/A");
                        stats.put("clientWithHighestSpent", clientWithHighestSpent);
                        break;
                }
                break;

            case "payment":
                switch (reportType) {
                    case "payment_details":
                        // Calculate total revenue and payment statistics
                        double totalRevenue = results.stream()
                            .mapToDouble(row -> {
                                Object amountObj = row.get("amount");
                                if (amountObj == null) {
                                    return 0.0;
                                }
                                if (!(amountObj instanceof Number)) {
                                    LOGGER.log(Level.WARNING, "Expected 'amount' to be a Number, but found: {0}", amountObj.getClass().getName());
                                    return 0.0;
                                }
                                return ((Number) amountObj).doubleValue();
                            })
                            .sum();
                        double avgPayment = (results.size() > 0) ? (totalRevenue / results.size()) : 0.0;
                        
                        // Calculate payment type distribution
                        Map<String, Long> paymentTypeCounts = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object paymentTypeObj = row.get("paymentType");
                                    return (paymentTypeObj != null) ? paymentTypeObj.toString() : "Unknown";
                                },
                                Collectors.counting()
                            ));
                        
                        // Calculate payment status distribution
                        Map<String, Long> paymentStatusCounts = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object paymentStatusObj = row.get("paymentStatus");
                                    return (paymentStatusObj != null) ? paymentStatusObj.toString() : "Unknown";
                                },
                                Collectors.counting()
                            ));
                        
                        stats.put("totalRevenue", String.format("RM%.2f", totalRevenue));
                        stats.put("averagePayment", String.format("RM%.2f", avgPayment));
                        stats.put("paymentTypeDistribution", paymentTypeCounts);
                        stats.put("paymentStatusDistribution", paymentStatusCounts);
                        
                        // Calculate revenue by payment type
                        Map<String, Double> revenueByPaymentType = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object paymentTypeObj = row.get("paymentType");
                                    return (paymentTypeObj != null) ? paymentTypeObj.toString() : "Unknown";
                                },
                                Collectors.summingDouble(row -> {
                                    Object amountObj = row.get("amount");
                                    if (amountObj == null) {
                                        return 0.0;
                                    }
                                    if (!(amountObj instanceof Number)) {
                                        LOGGER.log(Level.WARNING, "Expected 'amount' to be a Number, but found: {0}", amountObj.getClass().getName());
                                        return 0.0;
                                    }
                                    return ((Number) amountObj).doubleValue();
                                })
                            ));
                        stats.put("revenueByPaymentType", revenueByPaymentType);
                        break;

                    case "payment_summary":
                        // Total payment count and total amount
                        long totalPaymentCount = results.stream()
                            .mapToLong(row -> {
                                Object paymentCountObj = row.get("paymentCount");
                                if (paymentCountObj instanceof Number) {
                                    return ((Number) paymentCountObj).longValue();
                                }
                                return 0L;
                            })
                            .sum();
                        double totalSummaryAmount = results.stream()
                            .mapToDouble(row -> {
                                Object totalAmountObj = row.get("totalAmount");
                                if (totalAmountObj instanceof Number) {
                                    return ((Number) totalAmountObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .sum();
                        stats.put("totalPaymentCountSummary", totalPaymentCount);
                        stats.put("totalAmountSummary", String.format("RM%.2f", totalSummaryAmount));

                        // Payment status distribution for summary
                        Map<String, Long> paymentStatusSummary = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> { Object statusObj = row.get("paymentStatus"); return (statusObj != null) ? statusObj.toString() : "Unknown"; },
                                Collectors.counting()
                            ));
                        stats.put("paymentStatusSummaryDistribution", paymentStatusSummary);
                        break;

                    case "revenue_by_payment_type":
                        // Total revenue across all payment types
                        double overallTotalRevenue = results.stream()
                            .mapToDouble(row -> {
                                Object totalRevenueObj = row.get("totalRevenue");
                                if (totalRevenueObj instanceof Number) {
                                    return ((Number) totalRevenueObj).doubleValue();
                                }
                                return 0.0;
                            })
                            .sum();
                        stats.put("overallTotalRevenue", String.format("RM%.2f", overallTotalRevenue));

                        // Most and least revenue generating payment types
                        String mostRevenueType = results.stream()
                            .max(java.util.Comparator.comparingDouble(row -> {
                                Object totalRevenueObj = row.get("totalRevenue");
                                if (totalRevenueObj instanceof Number) {
                                    return ((Number) totalRevenueObj).doubleValue();
                                }
                                return 0.0;
                            }))
                            .map(row -> (String) row.get("paymentType"))
                            .orElse("N/A");
                        String leastRevenueType = results.stream()
                            .min(java.util.Comparator.comparingDouble(row -> {
                                Object totalRevenueObj = row.get("totalRevenue");
                                if (totalRevenueObj instanceof Number) {
                                    return ((Number) totalRevenueObj).doubleValue();
                                }
                                return 0.0;
                            }))
                            .map(row -> (String) row.get("paymentType"))
                            .orElse("N/A");
                        stats.put("mostRevenuePaymentType", mostRevenueType);
                        stats.put("leastRevenuePaymentType", leastRevenueType);
                        break;
                }
                break;

            case "maintenance":
                switch (reportType) {
                    case "maintenance_schedule":
                        // Count of maintenance schedules by status
                        Map<String, Long> scheduleStatusCounts = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> { Object statusObj = row.get("maintenanceStatus"); return (statusObj != null) ? statusObj.toString() : "Unknown"; },
                                Collectors.counting()
                            ));
                        stats.put("scheduleStatusCounts", scheduleStatusCounts);

                        // Earliest and latest scheduled maintenance dates
                        LocalDate earliestScheduleDate = results.stream()
                            .map(row -> {
                                Object dateObj = row.get("maintenanceDate");
                                if (dateObj instanceof java.sql.Date) {
                                    return ((java.sql.Date) dateObj).toLocalDate();
                                } else if (dateObj instanceof String) {
                                    try { return LocalDate.parse((String) dateObj); } catch (DateTimeParseException e) { LOGGER.log(Level.WARNING, "Failed to parse maintenanceDate for schedule: {0}", dateObj); }
                                }
                                return null;
                            })
                            .filter(java.util.Objects::nonNull)
                            .min(LocalDate::compareTo)
                            .orElse(null);
                        LocalDate latestScheduleDate = results.stream()
                            .map(row -> {
                                Object dateObj = row.get("maintenanceDate");
                                if (dateObj instanceof java.sql.Date) {
                                    return ((java.sql.Date) dateObj).toLocalDate();
                                } else if (dateObj instanceof String) {
                                    try { return LocalDate.parse((String) dateObj); } catch (DateTimeParseException e) { LOGGER.log(Level.WARNING, "Failed to parse maintenanceDate for schedule: {0}", dateObj); }
                                }
                                return null;
                            })
                            .filter(java.util.Objects::nonNull)
                            .max(LocalDate::compareTo)
                            .orElse(null);
                        stats.put("earliestScheduledMaintenance", earliestScheduleDate != null ? earliestScheduleDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "N/A");
                        stats.put("latestScheduledMaintenance", latestScheduleDate != null ? latestScheduleDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "N/A");
                        break;

                    case "maintenance_history":
                        // Calculate maintenance statistics
                        double totalCost = results.stream()
                            .mapToDouble(row -> {
                                Object maintenanceCostObj = row.get("maintenanceCost");
                                if (maintenanceCostObj == null) {
                                    return 0.0;
                                }
                                if (!(maintenanceCostObj instanceof Number)) {
                                    LOGGER.log(Level.WARNING, "Expected 'maintenanceCost' to be a Number, but found: {0}", maintenanceCostObj.getClass().getName());
                                    return 0.0;
                                }
                                return ((Number) maintenanceCostObj).doubleValue();
                            })
                            .sum();
                        double avgCost = (results.size() > 0) ? (totalCost / results.size()) : 0.0;
                        
                        // Calculate maintenance status distribution
                        Map<String, Long> statusCounts = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object maintenanceStatusObj = row.get("maintenanceStatus");
                                    return (maintenanceStatusObj != null) ? maintenanceStatusObj.toString() : "Unknown";
                                },
                                Collectors.counting()
                            ));
                        
                        // Calculate maintenance frequency by vehicle
                        Map<String, Long> maintenanceFrequency = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object vehicleIdObj = row.get("vehicleID");
                                    return (vehicleIdObj != null) ? vehicleIdObj.toString() : "Unknown";
                                },
                                Collectors.counting()
                            ));
                        stats.put("maintenanceFrequency", maintenanceFrequency);
                        
                        // Calculate average maintenance cost by vehicle
                        Map<String, Double> avgCostByVehicle = results.stream()
                            .collect(Collectors.groupingBy(
                                row -> {
                                    Object vehicleIdObj = row.get("vehicleID");
                                    return (vehicleIdObj != null) ? vehicleIdObj.toString() : "Unknown";
                                },
                                Collectors.averagingDouble(row -> {
                                    Object maintenanceCostObj = row.get("maintenanceCost");
                                    if (maintenanceCostObj == null) {
                                        return 0.0;
                                    }
                                    if (!(maintenanceCostObj instanceof Number)) {
                                        LOGGER.log(Level.WARNING, "Expected 'maintenanceCost' to be a Number, but found: {0}", maintenanceCostObj.getClass().getName());
                                        return 0.0;
                                    }
                                    return ((Number) maintenanceCostObj).doubleValue();
                                })
                            ));
                        
                        stats.put("totalMaintenanceCost", String.format("RM%.2f", totalCost));
                        stats.put("averageMaintenanceCost", String.format("RM%.2f", avgCost));
                        stats.put("maintenanceStatusDistribution", statusCounts);
                        stats.put("avgCostByVehicle", avgCostByVehicle);
                        break;
                }
                break;
        }
        
        return stats;
    }

    /**
     * Generates conclusions based on the report data and summary statistics.
     */
    private List<String> generateConclusions(String reportCategory, String reportType,
                                           List<Map<String, Object>> results,
                                           Map<String, Object> summaryStats) {
        List<String> conclusions = new ArrayList<>();

        if (!(Boolean) summaryStats.get("hasData")) {
            conclusions.add("No data available for the selected period.");
            return conclusions;
        }

        switch (reportCategory) {
            case "user":
                switch (reportType) {
                    case "detailed_registrations":
                        Map<String, Long> userRoleDistribution = (Map<String, Long>) summaryStats.get("userRoleDistribution");
                        if (userRoleDistribution != null && !userRoleDistribution.isEmpty()) {
                            conclusions.add("User role distribution: " + userRoleDistribution.entrySet().stream()
                                .map(entry -> entry.getKey() + ": " + entry.getValue())
                                .collect(Collectors.joining(", ")) + ".");
                        }
                        String newestRegistrationDate = (String) summaryStats.get("newestRegistrationDate");
                        String oldestRegistrationDate = (String) summaryStats.get("oldestRegistrationDate");
                        if (!"N/A".equals(newestRegistrationDate)) {
                            conclusions.add(String.format("Newest user registered on: %s.", newestRegistrationDate));
                        }
                        if (!"N/A".equals(oldestRegistrationDate)) {
                            conclusions.add(String.format("Oldest user registered on: %s.", oldestRegistrationDate));
                        }
                        break;
                    case "summary":
                        long totalUsers = (long) summaryStats.getOrDefault("totalUsers", 0L);
                        if (totalUsers > 0) {
                            conclusions.add(String.format("Total number of users: %d.", totalUsers));
                        }
                        String mostPopulousRole = (String) summaryStats.get("mostPopulousRole");
                        if (!"N/A".equals(mostPopulousRole)) {
                            conclusions.add(String.format("The most common user role is: %s.", mostPopulousRole));
                        }
                        break;
                }
                break;
            case "vehicle":
                switch (reportType) {
                    case "vehicle_list":
                        double availablePercentage = 0.0;
                        Object availablePercentageObj = summaryStats.get("availablePercentage");
                        if (availablePercentageObj instanceof String) {
                            try {
                                availablePercentage = Double.parseDouble(((String) availablePercentageObj).replace("%", ""));
                            } catch (NumberFormatException e) {
                                LOGGER.log(Level.WARNING, "Failed to parse availablePercentage: {0}", availablePercentageObj);
                            }
                        }

                        if (availablePercentage < 30 && availablePercentage != 0.0) {
                            conclusions.add("Critical: Vehicle availability is very low. Consider expanding the fleet.");
                        } else if (availablePercentage < 50 && availablePercentage != 0.0) {
                            conclusions.add("Warning: Vehicle availability is below optimal levels.");
                        }

                        String mostCommonCategory = (String) summaryStats.get("mostCommonCategory");
                        String leastCommonCategory = (String) summaryStats.get("leastCommonCategory");
                        if (mostCommonCategory != null && !"N/A".equals(mostCommonCategory)) {
                             conclusions.add(String.format("Most common vehicle category is %s, indicating customer preference.", mostCommonCategory));
                        }
                        if (leastCommonCategory != null && !"N/A".equals(leastCommonCategory)) {
                            conclusions.add(String.format("Least common vehicle category is %s, consider reviewing its market demand.", leastCommonCategory));
                        }

                        Map<String, Double> avgRatesByCategory = (Map<String, Double>) summaryStats.get("avgRatesByCategory");
                        if (avgRatesByCategory != null && !avgRatesByCategory.isEmpty()) {
                            String highestRateCategory = avgRatesByCategory.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse("N/A");
                            if (!"N/A".equals(highestRateCategory)) {
                                conclusions.add(String.format("Highest average rate is in the %s category.", highestRateCategory));
                            }
                        }

                        String newestVehicle = (String) summaryStats.get("newestVehicle");
                        String oldestVehicle = (String) summaryStats.get("oldestVehicle");
                        if (newestVehicle != null && !"N/A".equals(newestVehicle)) {
                            conclusions.add(String.format("Newest vehicle in fleet: %s", newestVehicle));
                        }
                        if (oldestVehicle != null && !"N/A".equals(oldestVehicle)) {
                            conclusions.add(String.format("Oldest vehicle in fleet: %s - consider replacement or major maintenance", oldestVehicle));
                        }
                        break;

                    case "availability_summary":
                        long totalAvailable = (long) summaryStats.getOrDefault("totalAvailableVehicles", 0L);
                        long totalUnavailable = (long) summaryStats.getOrDefault("totalUnavailableVehicles", 0L);
                        String percentageAvailable = (String) summaryStats.get("percentageAvailable");
                        String percentageUnavailable = (String) summaryStats.get("percentageUnavailable");

                        conclusions.add(String.format("Total available vehicles: %d (%s).", totalAvailable, percentageAvailable));
                        conclusions.add(String.format("Total unavailable vehicles: %d (%s).", totalUnavailable, percentageUnavailable));
                        if (totalAvailable == 0 && totalUnavailable > 0) {
                            conclusions.add("Action Required: All vehicles are currently unavailable.");
                        }
                        break;

                    case "usage_summary":
                        String avgBookingsPerVehicle = (String) summaryStats.get("averageBookingsPerVehicle");
                        String mostBookedVehicle = (String) summaryStats.get("mostBookedVehicle");
                        String leastBookedVehicle = (String) summaryStats.get("leastBookedVehicle");

                        if (avgBookingsPerVehicle != null) {
                            conclusions.add(String.format("Average bookings per vehicle: %s.", avgBookingsPerVehicle));
                        }
                        if (!"N/A".equals(mostBookedVehicle)) {
                            conclusions.add(String.format("Vehicle with most bookings: %s.", mostBookedVehicle));
                        }
                        if (!"N/A".equals(leastBookedVehicle)) {
                            conclusions.add(String.format("Vehicle with least bookings: %s.", leastBookedVehicle));
                        }
                        break;

                    case "mileage_report":
                        String avgMileage = (String) summaryStats.get("averageMileage");
                        String highestMileageVehicle = (String) summaryStats.get("highestMileageVehicle");
                        String lowestMileageVehicle = (String) summaryStats.get("lowestMileageVehicle");

                        if (avgMileage != null) {
                            conclusions.add(String.format("Average vehicle mileage: %s.", avgMileage));
                        }
                        if (!"N/A".equals(highestMileageVehicle)) {
                            conclusions.add(String.format("Vehicle with highest mileage: %s. Consider maintenance.", highestMileageVehicle));
                        }
                        if (!"N/A".equals(lowestMileageVehicle)) {
                            conclusions.add(String.format("Vehicle with lowest mileage: %s.", lowestMileageVehicle));
                        }
                        break;

                    case "rental_performance":
                        String bestPerformingVehicle = (String) summaryStats.get("bestPerformingVehicle");
                        String worstPerformingVehicle = (String) summaryStats.get("worstPerformingVehicle");
                        if (bestPerformingVehicle != null && !"N/A".equals(bestPerformingVehicle)) {
                            conclusions.add(String.format("Best performing vehicle is %s, consider acquiring more of this model.", bestPerformingVehicle));
                        }
                        if (worstPerformingVehicle != null && !"N/A".equals(worstPerformingVehicle)) {
                             conclusions.add(String.format("Worst performing vehicle is %s, review its pricing or consider removal from fleet.", worstPerformingVehicle));
                        }

                        Map<String, Double> revenuePerBooking = (Map<String, Double>) summaryStats.get("revenuePerBooking");
                        if (revenuePerBooking != null && !revenuePerBooking.isEmpty()) {
                            String highestRevenuePerBooking = revenuePerBooking.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse("N/A");
                            if (!"N/A".equals(highestRevenuePerBooking)) {
                                conclusions.add(String.format("Highest revenue per booking: %s", highestRevenuePerBooking));
                            }
                        }
                        break;
                }
                break;

            case "booking":
                switch (reportType) {
                    case "detailed_bookings":
                        Map<String, Long> statusDistribution = (Map<String, Long>) summaryStats.get("statusDistribution");
                        if (statusDistribution != null) {
                            long cancelledCount = statusDistribution.getOrDefault("CANCELLED", 0L);
                            double cancellationRate = (results.size() > 0) ? ((double) cancelledCount / results.size() * 100) : 0.0;
                            if (cancellationRate > 20) {
                                conclusions.add("High cancellation rate detected. Review booking policies and pricing.");
                            }
                        }

                        String avgDuration = (String) summaryStats.get("averageBookingDuration");
                        String avgCost = (String) summaryStats.get("averageBookingCost");
                        if (avgDuration != null) {
                            conclusions.add(String.format("Average booking duration is %s", avgDuration));
                        }
                        if (avgCost != null) {
                            conclusions.add(String.format("Average booking cost is %s", avgCost));
                        }

                        Map<DayOfWeek, Long> bookingsByDay = (Map<DayOfWeek, Long>) summaryStats.get("bookingsByDay");
                        if (bookingsByDay != null && !bookingsByDay.isEmpty()) {
                            DayOfWeek busiestDay = bookingsByDay.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse(null);
                            if (busiestDay != null) {
                                conclusions.add(String.format("Busiest booking day is %s, consider adjusting pricing for peak demand.", busiestDay));
                            }
                        }
                        break;

                    case "booking_summary":
                        Map<String, Long> bookingStatusSummary = (Map<String, Long>) summaryStats.get("bookingStatusSummary");
                        long totalBookingCount = (long) summaryStats.getOrDefault("totalBookingCount", 0L);
                        String totalRevenueForBookings = (String) summaryStats.get("totalRevenueForBookings");

                        if (totalBookingCount > 0) {
                            conclusions.add(String.format("Total bookings: %d.", totalBookingCount));
                        }
                        if (bookingStatusSummary != null && !bookingStatusSummary.isEmpty()) {
                            conclusions.add("Booking status distribution: " + bookingStatusSummary.entrySet().stream()
                                .map(entry -> entry.getKey() + ": " + entry.getValue())
                                .collect(Collectors.joining(", ")) + ".");
                        }
                        if (totalRevenueForBookings != null) {
                            conclusions.add(String.format("Total revenue from summarized bookings: %s.", totalRevenueForBookings));
                        }
                        break;

                    case "bookings_by_client":
                        String avgBookingsPerClient = (String) summaryStats.get("averageBookingsPerClient");
                        String avgSpentPerClient = (String) summaryStats.get("averageSpentPerClient");
                        String clientWithMostBookings = (String) summaryStats.get("clientWithMostBookings");
                        String clientWithHighestSpent = (String) summaryStats.get("clientWithHighestSpent");

                        if (avgBookingsPerClient != null) {
                            conclusions.add(String.format("Average bookings per client: %s.", avgBookingsPerClient));
                        }
                        if (avgSpentPerClient != null) {
                            conclusions.add(String.format("Average total spent per client: %s.", avgSpentPerClient));
                        }
                        if (!"N/A".equals(clientWithMostBookings)) {
                            conclusions.add(String.format("Client with most bookings: %s.", clientWithMostBookings));
                        }
                        if (!"N/A".equals(clientWithHighestSpent)) {
                            conclusions.add(String.format("Client with highest total spent: %s.", clientWithHighestSpent));
                        }
                        break;
                }
                break;

            case "payment":
                switch (reportType) {
                    case "payment_details":
                        double totalRevenue = 0.0;
                        Object totalRevenueObj = summaryStats.get("totalRevenue");
                        if (totalRevenueObj instanceof String) {
                            try {
                                totalRevenue = Double.parseDouble(((String) totalRevenueObj).replace("RM", ""));
                            } catch (NumberFormatException e) {
                                LOGGER.log(Level.WARNING, "Failed to parse totalRevenue: {0}", totalRevenueObj);
                            }
                        }

                        double avgPayment = 0.0;
                        Object avgPaymentObj = summaryStats.get("averagePayment");
                        if (avgPaymentObj instanceof String) {
                            try {
                                avgPayment = Double.parseDouble(((String) avgPaymentObj).replace("RM", ""));
                            } catch (NumberFormatException e) {
                                LOGGER.log(Level.WARNING, "Failed to parse averagePayment: {0}", avgPaymentObj);
                            }
                        }

                        conclusions.add(String.format("Total revenue: %s", summaryStats.get("totalRevenue")));
                        conclusions.add(String.format("Average payment amount: %s", summaryStats.get("averagePayment")));

                        Map<String, Long> paymentTypeDistribution = (Map<String, Long>) summaryStats.get("paymentTypeDistribution");
                        if (paymentTypeDistribution != null && !paymentTypeDistribution.isEmpty()) {
                            String mostCommonPaymentType = paymentTypeDistribution.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse("N/A");
                            if (!"N/A".equals(mostCommonPaymentType)) {
                                conclusions.add(String.format("Most common payment method: %s", mostCommonPaymentType));
                            }
                        }

                        Map<String, Double> revenueByPaymentType = (Map<String, Double>) summaryStats.get("revenueByPaymentType");
                        if (revenueByPaymentType != null && !revenueByPaymentType.isEmpty()) {
                            String highestRevenueType = revenueByPaymentType.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse("N/A");
                            if (!"N/A".equals(highestRevenueType)) {
                                conclusions.add(String.format("Highest revenue generating payment method: %s", highestRevenueType));
                            }
                        }

                        if (avgPayment != 0.0 && avgPayment < 100) {
                            conclusions.add("Average payment amount is low. Consider reviewing pricing strategy.");
                        }
                        break;

                    case "payment_summary":
                        long totalPaymentCountSummary = (long) summaryStats.getOrDefault("totalPaymentCountSummary", 0L);
                        String totalAmountSummary = (String) summaryStats.get("totalAmountSummary");
                        Map<String, Long> paymentStatusSummaryDistribution = (Map<String, Long>) summaryStats.get("paymentStatusSummaryDistribution");

                        if (totalPaymentCountSummary > 0) {
                            conclusions.add(String.format("Total payments: %d.", totalPaymentCountSummary));
                        }
                        if (totalAmountSummary != null) {
                            conclusions.add(String.format("Total amount processed: %s.", totalAmountSummary));
                        }
                        if (paymentStatusSummaryDistribution != null && !paymentStatusSummaryDistribution.isEmpty()) {
                            conclusions.add("Payment status distribution: " + paymentStatusSummaryDistribution.entrySet().stream()
                                .map(entry -> entry.getKey() + ": " + entry.getValue())
                                .collect(Collectors.joining(", ")) + ".");
                        }
                        break;

                    case "revenue_by_payment_type":
                        String overallTotalRevenue = (String) summaryStats.get("overallTotalRevenue");
                        String mostRevenuePaymentType = (String) summaryStats.get("mostRevenuePaymentType");
                        String leastRevenuePaymentType = (String) summaryStats.get("leastRevenuePaymentType");

                        if (overallTotalRevenue != null) {
                            conclusions.add(String.format("Overall total revenue: %s.", overallTotalRevenue));
                        }
                        if (!"N/A".equals(mostRevenuePaymentType)) {
                            conclusions.add(String.format("Most revenue generating payment type: %s.", mostRevenuePaymentType));
                        }
                        if (!"N/A".equals(leastRevenuePaymentType)) {
                            conclusions.add(String.format("Least revenue generating payment type: %s.", leastRevenuePaymentType));
                        }
                        break;
                }
                break;

            case "maintenance":
                switch (reportType) {
                    case "maintenance_schedule":
                        Map<String, Long> scheduleStatusCounts = (Map<String, Long>) summaryStats.get("scheduleStatusCounts");
                        String earliestScheduledMaintenance = (String) summaryStats.get("earliestScheduledMaintenance");
                        String latestScheduledMaintenance = (String) summaryStats.get("latestScheduledMaintenance");

                        if (scheduleStatusCounts != null && !scheduleStatusCounts.isEmpty()) {
                            conclusions.add("Maintenance schedule status distribution: " + scheduleStatusCounts.entrySet().stream()
                                .map(entry -> entry.getKey() + ": " + entry.getValue())
                                .collect(Collectors.joining(", ")) + ".");
                        }
                        if (!"N/A".equals(earliestScheduledMaintenance)) {
                            conclusions.add(String.format("Earliest scheduled maintenance: %s.", earliestScheduledMaintenance));
                        }
                        if (!"N/A".equals(latestScheduledMaintenance)) {
                            conclusions.add(String.format("Latest scheduled maintenance: %s.", latestScheduledMaintenance));
                        }
                        break;

                    case "maintenance_history":
                        double totalCost = 0.0;
                        Object totalCostObj = summaryStats.get("totalMaintenanceCost");
                        if (totalCostObj instanceof String) {
                            try {
                                totalCost = Double.parseDouble(((String) totalCostObj).replace("RM", ""));
                            } catch (NumberFormatException e) {
                                LOGGER.log(Level.WARNING, "Failed to parse totalMaintenanceCost: {0}", totalCostObj);
                            }
                        }

                        String avgCost = (String) summaryStats.get("averageMaintenanceCost");
                        conclusions.add(String.format("Total maintenance cost: %s", summaryStats.get("totalMaintenanceCost")));
                        if (avgCost != null) {
                            conclusions.add(String.format("Average maintenance cost: %s", avgCost));
                        }

                        Map<String, Long> maintenanceFrequency = (Map<String, Long>) summaryStats.get("maintenanceFrequency");
                        if (maintenanceFrequency != null && !maintenanceFrequency.isEmpty()) {
                            String mostFrequentMaintenance = maintenanceFrequency.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse("N/A");
                            if (!"N/A".equals(mostFrequentMaintenance)) {
                                conclusions.add(String.format("Vehicle ID %s requires most frequent maintenance - investigate potential issues", mostFrequentMaintenance));
                            }
                        }

                        Map<String, Double> avgCostByVehicle = (Map<String, Double>) summaryStats.get("avgCostByVehicle");
                        if (avgCostByVehicle != null && !avgCostByVehicle.isEmpty()) {
                            String highestCostVehicle = avgCostByVehicle.entrySet().stream()
                                .max(Map.Entry.comparingByValue())
                                .map(Map.Entry::getKey)
                                .orElse("N/A");
                            if (!"N/A".equals(highestCostVehicle)) {
                                conclusions.add(String.format("Vehicle ID %s has highest average maintenance cost - consider replacement", highestCostVehicle));
                            }
                        }

                        if (totalCost != 0.0 && totalCost > 10000) {
                            conclusions.add("High maintenance costs detected. Consider preventive maintenance program.");
                        }
                        break;

                    case "cost_analysis":
                        String overallCostAnalysisTotal = (String) summaryStats.get("overallCostAnalysisTotal");
                        String averageCostPerVehicleAnalysis = (String) summaryStats.get("averageCostPerVehicleAnalysis");
                        String highestCostVehicleAnalysis = (String) summaryStats.get("highestCostVehicleAnalysis");
                        String lowestCostVehicleAnalysis = (String) summaryStats.get("lowestCostVehicleAnalysis");

                        if (overallCostAnalysisTotal != null) {
                            conclusions.add(String.format("Overall maintenance cost: %s.", overallCostAnalysisTotal));
                        }
                        if (averageCostPerVehicleAnalysis != null) {
                            conclusions.add(String.format("Average maintenance cost per vehicle: %s.", averageCostPerVehicleAnalysis));
                        }
                        if (!"N/A".equals(highestCostVehicleAnalysis)) {
                            conclusions.add(String.format("Vehicle with highest maintenance cost: %s. Investigate further.", highestCostVehicleAnalysis));
                        }
                        if (!"N/A".equals(lowestCostVehicleAnalysis)) {
                            conclusions.add(String.format("Vehicle with lowest maintenance cost: %s.", lowestCostVehicleAnalysis));
                        }
                        break;
                }
                break;

            case "rental":
                switch (reportType) {
                    case "detailed_rentals":
                        String averageRentalDuration = (String) summaryStats.get("averageRentalDuration");
                        String averageRentalCost = (String) summaryStats.get("averageRentalCost");
                        String mostRentedVehicle = (String) summaryStats.get("mostRentedVehicle");
                        String leastRentedVehicle = (String) summaryStats.get("leastRentedVehicle");

                        if (averageRentalDuration != null) {
                            conclusions.add(String.format("Average rental duration: %s.", averageRentalDuration));
                        }
                        if (averageRentalCost != null) {
                            conclusions.add(String.format("Average rental cost: %s.", averageRentalCost));
                        }
                        if (!"N/A".equals(mostRentedVehicle)) {
                            conclusions.add(String.format("Most frequently rented vehicle: %s.", mostRentedVehicle));
                        }
                        if (!"N/A".equals(leastRentedVehicle)) {
                            conclusions.add(String.format("Least frequently rented vehicle: %s.", leastRentedVehicle));
                        }
                        break;

                    case "revenue_summary":
                        String totalSummaryRevenue = (String) summaryStats.get("totalSummaryRevenue");
                        String averageDailyRevenue = (String) summaryStats.get("averageDailyRevenue");
                        String highestRevenueDay = (String) summaryStats.get("highestRevenueDay");
                        String lowestRevenueDay = (String) summaryStats.get("lowestRevenueDay");

                        if (totalSummaryRevenue != null) {
                            conclusions.add(String.format("Total revenue during this period: %s.", totalSummaryRevenue));
                        }
                        if (averageDailyRevenue != null) {
                            conclusions.add(String.format("Average daily revenue: %s.", averageDailyRevenue));
                        }
                        if (!"N/A".equals(highestRevenueDay)) {
                            conclusions.add(String.format("Highest revenue day: %s.", highestRevenueDay));
                        }
                        if (!"N/A".equals(lowestRevenueDay)) {
                            conclusions.add(String.format("Lowest revenue day: %s.", lowestRevenueDay));
                        }
                        break;
                }
                break;

            default:
                throw new IllegalArgumentException("Invalid report category: " + reportCategory);
        }

        return conclusions;
    }

    /**
     * Generates a report based on the provided parameters.
     *
     * @param reportCategory the category of the report
     * @param reportType the type of the report
     * @param dateRangeType the date range type
     * @param startDate the start date
     * @param endDate the end date
     * @param role the user role
     * @param bookingStatus the booking status
     * @param vehicleId the vehicle ID
     * @param category the vehicle category
     * @param availability the vehicle availability
     * @param paymentType the payment type
     * @param paymentStatus the payment status
     * @param maintenanceStatus the maintenance status
     * @return the report result
     * @throws SQLException if a database error occurs
     * @throws ClassNotFoundException if the database driver is not found
     */
    public ReportResult generateReport(String reportCategory, String reportType, String dateRangeType,
            String startDate, String endDate, String role, String bookingStatus,
            String vehicleId, String category, String availability,
            String paymentType, String paymentStatus, String maintenanceStatus)
            throws SQLException, ClassNotFoundException {

        // Validate and parse dates
        LocalDate start, end;
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
        LocalDate today = LocalDate.now();
        LOGGER.log(Level.INFO, "Today's date: {0}", today);

        switch (dateRangeType != null ? dateRangeType : "custom") {
            case "today":
                start = today;
                end = today;
                break;
            case "yesterday":
                start = today.minusDays(1);
                end = today.minusDays(1);
                break;
            case "this_month":
                start = today.withDayOfMonth(1);
                end = today;
                break;
            case "last_month":
                LocalDate lastMonth = today.minusMonths(1);
                start = lastMonth.withDayOfMonth(1);
                end = lastMonth.withDayOfMonth(lastMonth.lengthOfMonth());
                break;
            case "last_7_days":
                start = today.minusDays(7);
                end = today;
                break;
            case "custom":
            default:
                try {
                    start = LocalDate.parse(startDate, formatter);
                    end = LocalDate.parse(endDate, formatter);
                } catch (Exception e) {
                    LOGGER.log(Level.SEVERE, "Failed to parse dates: startDate={0}, endDate={1}, Error={2}",
                            new Object[]{startDate, endDate, e.getMessage()});
                    throw new IllegalArgumentException("Invalid date format. Please use YYYY-MM-DD.");
                }
                break;
        }

        // Log calculated date range
        LOGGER.log(Level.INFO, "Calculated date range: start={0}, end={1}", new Object[]{start, end});

        // Prepare parameters for SQL query
        List<Object> params = new ArrayList<>();
        String query = "";
        String reportTitle = "";
        Map<String, String> headers = new HashMap<>();
        List<Map<String, Object>> results = new ArrayList<>();

        Connection conn = null;
        try {
            // Get database connection
            LOGGER.log(Level.INFO, "Establishing database connection...");
            conn = DBConnection.getConnection();
            LOGGER.log(Level.INFO, "Database connection established successfully.");

            // Handle different report categories and types
            switch (reportCategory) {
                case "user":
                    switch (reportType) {
                        case "detailed_registrations":
                            reportTitle = "USER - DETAILED REGISTRATIONS";
                            params.add(start.toString());
                            params.add(end.toString());
                            if (role != null && !role.isEmpty()) {
                                params.add(role);
                            }
                            query = "SELECT u.userID, u.username, u.role, u.createdAt, "
                                    + "c.name, c.email, c.phoneNumber, a.email AS adminEmail "
                                    + "FROM user u "
                                    + "LEFT JOIN client c ON u.userID = c.userID "
                                    + "LEFT JOIN administrator a ON u.userID = a.userID "
                                    + "WHERE u.createdAt BETWEEN ? AND ? "
                                    + (role != null && !role.isEmpty() ? "AND u.role = ?" : "");
                            headers.put("userID", "User ID");
                            headers.put("username", "Username");
                            headers.put("role", "Role");
                            headers.put("createdAt", "Created At");
                            headers.put("name", "Name");
                            headers.put("email", "Email");
                            headers.put("phoneNumber", "Phone Number");
                            headers.put("adminEmail", "Admin Email");
                            break;

                        case "summary":
                            reportTitle = "USER - SUMMARY";
                            params.add(start.toString());
                            params.add(end.toString());
                            query = "SELECT u.role, COUNT(*) AS userCount "
                                    + "FROM user u "
                                    + "WHERE u.createdAt BETWEEN ? AND ? "
                                    + "GROUP BY u.role";
                            headers.put("role", "Role");
                            headers.put("userCount", "User Count");
                            break;

                        default:
                            throw new IllegalArgumentException("Invalid report type for user category: " + reportType);
                    }
                    break;

                case "vehicle":
                    switch (reportType) {
                        case "vehicle_list":
                            reportTitle = "VEHICLE - DETAILED INVENTORY";
                            StringBuilder vehicleQuery = new StringBuilder(
                                    "SELECT v.vehicleID, v.model, v.brand, v.manufacturingYear, v.availability, "
                                    + "v.category, v.fuelType, v.transmissionType, v.mileage, v.ratePerDay "
                                    + "FROM vehicles v "
                                    + "WHERE 1=1 ");
                            if (category != null && !category.isEmpty()) {
                                vehicleQuery.append(" AND v.category = ? ");
                                params.add(category);
                            }
                            if (availability != null && !availability.isEmpty()) {
                                vehicleQuery.append(" AND v.availability = ? ");
                                params.add(availability.equals("1") ? 1 : 0);
                            }
                            query = vehicleQuery.toString();
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Model");
                            headers.put("brand", "Brand");
                            headers.put("manufacturingYear", "Manufacturing Year");
                            headers.put("availability", "Availability");
                            headers.put("category", "Category");
                            headers.put("fuelType", "Fuel Type");
                            headers.put("transmissionType", "Transmission Type");
                            headers.put("mileage", "Mileage");
                            headers.put("ratePerDay", "Rate Per Day");
                            break;

                        case "availability_summary":
                            reportTitle = "VEHICLE - AVAILABILITY SUMMARY";
                            query = "SELECT v.availability, COUNT(*) AS vehicleCount "
                                    + "FROM vehicles v "
                                    + "WHERE 1=1 "
                                    + (category != null && !category.isEmpty() ? "AND v.category = ? " : "")
                                    + "GROUP BY v.availability";
                            if (category != null && !category.isEmpty()) {
                                params.add(category);
                            }
                            headers.put("availability", "Availability");
                            headers.put("vehicleCount", "Vehicle Count");
                            break;

                        case "usage_summary":
                            reportTitle = "VEHICLE - USAGE SUMMARY";
                            StringBuilder usageQuery = new StringBuilder(
                                    "SELECT v.vehicleID, v.model, v.category, COUNT(bv.bookingID) AS bookingCount "
                                    + "FROM vehicles v "
                                    + "LEFT JOIN bookingvehicle bv ON v.vehicleID = bv.vehicleID "
                                    + "LEFT JOIN booking b ON bv.bookingID = b.bookingID "
                                    + "AND b.startDate BETWEEN ? AND ? "
                                    + "WHERE 1=1 ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (category != null && !category.isEmpty()) {
                                usageQuery.append("AND v.category = ? ");
                                params.add(category);
                            }
                            if (availability != null && !availability.isEmpty()) {
                                usageQuery.append("AND v.availability = ? ");
                                params.add(availability.equals("1") ? 1 : 0);
                            }
                            usageQuery.append("GROUP BY v.vehicleID, v.model, v.category");
                            query = usageQuery.toString();
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Model");
                            headers.put("category", "Category");
                            headers.put("bookingCount", "Booking Count");
                            break;

                        case "mileage_report":
                            reportTitle = "VEHICLE - MILEAGE REPORT";
                            StringBuilder mileageQuery = new StringBuilder(
                                    "SELECT v.vehicleID, v.model, v.category, v.mileage "
                                    + "FROM vehicles v "
                                    + "WHERE 1=1 ");
                            if (category != null && !category.isEmpty()) {
                                mileageQuery.append("AND v.category = ? ");
                                params.add(category);
                            }
                            if (availability != null && !availability.isEmpty()) {
                                mileageQuery.append("AND v.availability = ? ");
                                params.add(availability.equals("1") ? 1 : 0);
                            }
                            query = mileageQuery.toString();
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Model");
                            headers.put("category", "Category");
                            headers.put("mileage", "Mileage");
                            break;

                        case "rental_performance":
                            reportTitle = "VEHICLE - RENTAL PERFORMANCE";
                            StringBuilder perfQuery = new StringBuilder(
                                    "SELECT v.vehicleID, v.model, v.category, SUM(b.totalCost) AS totalRevenue, COUNT(bv.bookingID) AS bookingCount "
                                    + "FROM vehicles v "
                                    + "LEFT JOIN bookingvehicle bv ON v.vehicleID = bv.vehicleID "
                                    + "LEFT JOIN booking b ON bv.bookingID = b.bookingID "
                                    + "AND b.startDate BETWEEN ? AND ? "
                                    + "WHERE 1=1 ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (category != null && !category.isEmpty()) {
                                perfQuery.append("AND v.category = ? ");
                                params.add(category);
                            }
                            if (availability != null && !availability.isEmpty()) {
                                perfQuery.append("AND v.availability = ? ");
                                params.add(availability.equals("1") ? 1 : 0);
                            }
                            perfQuery.append("GROUP BY v.vehicleID, v.model, v.category");
                            query = perfQuery.toString();
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Model");
                            headers.put("category", "Category");
                            headers.put("totalRevenue", "Total Revenue");
                            headers.put("bookingCount", "Booking Count");
                            break;

                        default:
                            throw new IllegalArgumentException("Invalid report type for vehicle category: " + reportType);
                    }
                    break;

                case "booking":
                    switch (reportType) {
                        case "detailed_bookings":
                            reportTitle = "BOOKING - DETAILED BOOKINGS";
                            StringBuilder bookingQuery = new StringBuilder(
                                    "SELECT b.bookingID, bv.vehicleID, v.model, b.clientID, c.name AS clientName, "
                                    + "b.startDate, b.endDate, b.totalCost, b.bookingStatus "
                                    + "FROM booking b "
                                    + "JOIN bookingvehicle bv ON b.bookingID = bv.bookingID "
                                    + "JOIN vehicles v ON bv.vehicleID = v.vehicleID "
                                    + "JOIN client c ON b.clientID = c.clientID "
                                    + "WHERE b.startDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (bookingStatus != null && !bookingStatus.isEmpty()) {
                                bookingQuery.append("AND b.bookingStatus = ? ");
                                params.add(bookingStatus);
                            }
                            if (vehicleId != null && !vehicleId.isEmpty()) {
                                bookingQuery.append("AND bv.vehicleID = ? ");
                                params.add(vehicleId);
                            }
                            query = bookingQuery.toString();
                            headers.put("bookingID", "Booking ID");
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Vehicle Model");
                            headers.put("clientID", "Client ID");
                            headers.put("clientName", "Client Name");
                            headers.put("startDate", "Start Date");
                            headers.put("endDate", "End Date");
                            headers.put("totalCost", "Total Cost");
                            headers.put("bookingStatus", "Status");
                            break;

                        case "booking_summary":
                            reportTitle = "BOOKING - SUMMARY";
                            StringBuilder summaryQuery = new StringBuilder(
                                    "SELECT b.bookingStatus, COUNT(*) AS bookingCount "
                                    + "FROM booking b "
                                    + "JOIN bookingvehicle bv ON b.bookingID = bv.bookingID "
                                    + "WHERE b.startDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (vehicleId != null && !vehicleId.isEmpty()) {
                                summaryQuery.append("AND bv.vehicleID = ? ");
                                params.add(vehicleId);
                            }
                            summaryQuery.append("GROUP BY b.bookingStatus");
                            query = summaryQuery.toString();
                            headers.put("bookingStatus", "Status");
                            headers.put("bookingCount", "Booking Count");
                            break;

                        case "bookings_by_client":
                            reportTitle = "BOOKING - BOOKINGS BY CLIENT";
                            StringBuilder clientQuery = new StringBuilder(
                                    "SELECT b.clientID, c.name AS clientName, COUNT(b.bookingID) AS bookingCount, SUM(b.totalCost) AS totalSpent "
                                    + "FROM booking b "
                                    + "JOIN bookingvehicle bv ON b.bookingID = bv.bookingID "
                                    + "JOIN client c ON b.clientID = c.clientID "
                                    + "WHERE b.startDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (bookingStatus != null && !bookingStatus.isEmpty()) {
                                clientQuery.append("AND b.bookingStatus = ? ");
                                params.add(bookingStatus);
                            }
                            if (vehicleId != null && !vehicleId.isEmpty()) {
                                clientQuery.append("AND bv.vehicleID = ? ");
                                params.add(vehicleId);
                            }
                            clientQuery.append("GROUP BY b.clientID, c.name");
                            query = clientQuery.toString();
                            headers.put("clientID", "Client ID");
                            headers.put("clientName", "Client Name");
                            headers.put("bookingCount", "Booking Count");
                            headers.put("totalSpent", "Total Spent");
                            break;

                        default:
                            throw new IllegalArgumentException("Invalid report type for booking category: " + reportType);
                    }
                    break;

                case "payment":
                    switch (reportType) {
                        case "payment_details":
                            reportTitle = "PAYMENT - DETAILS";
                            StringBuilder paymentQuery = new StringBuilder(
                                    "SELECT p.paymentID, p.bookingID, b.clientID, c.name AS clientName, p.paymentDate, "
                                    + "p.amount, p.paymentType, p.paymentStatus "
                                    + "FROM payment p "
                                    + "JOIN booking b ON p.bookingID = b.bookingID "
                                    + "JOIN client c ON b.clientID = c.clientID "
                                    + "WHERE p.paymentDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (paymentType != null && !paymentType.isEmpty()) {
                                paymentQuery.append("AND p.paymentType = ? ");
                                params.add(paymentType);
                            }
                            if (paymentStatus != null && !paymentStatus.isEmpty()) {
                                paymentQuery.append("AND p.paymentStatus = ? ");
                                params.add(paymentStatus);
                            }
                            query = paymentQuery.toString();
                            headers.put("paymentID", "Payment ID");
                            headers.put("bookingID", "Booking ID");
                            headers.put("clientID", "Client ID");
                            headers.put("clientName", "Client Name");
                            headers.put("paymentDate", "Payment Date");
                            headers.put("amount", "Amount");
                            headers.put("paymentType", "Payment Type");
                            headers.put("paymentStatus", "Status");
                            break;

                        case "payment_summary":
                            reportTitle = "PAYMENT - SUMMARY";
                            StringBuilder paymentSummaryQuery = new StringBuilder(
                                    "SELECT p.paymentStatus, COUNT(*) AS paymentCount, SUM(p.amount) AS totalAmount "
                                    + "FROM payment p "
                                    + "WHERE p.paymentDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (paymentType != null && !paymentType.isEmpty()) {
                                paymentSummaryQuery.append("AND p.paymentType = ? ");
                                params.add(paymentType);
                            }
                            paymentSummaryQuery.append("GROUP BY p.paymentStatus");
                            query = paymentSummaryQuery.toString();
                            headers.put("paymentStatus", "Status");
                            headers.put("paymentCount", "Payment Count");
                            headers.put("totalAmount", "Total Amount");
                            break;

                        case "revenue_by_payment_type":
                            reportTitle = "PAYMENT - REVENUE BY PAYMENT TYPE";
                            query = "SELECT p.paymentType, SUM(p.amount) AS totalRevenue "
                                    + "FROM payment p "
                                    + "WHERE p.paymentDate BETWEEN ? AND ? "
                                    + (paymentStatus != null && !paymentStatus.isEmpty() ? "AND p.paymentStatus = ? " : "")
                                    + "GROUP BY p.paymentType";
                            params.add(start.toString());
                            params.add(end.toString());
                            if (paymentStatus != null && !paymentStatus.isEmpty()) {
                                params.add(paymentStatus);
                            }
                            headers.put("paymentType", "Payment Type");
                            headers.put("totalRevenue", "Total Revenue");
                            break;

                        default:
                            throw new IllegalArgumentException("Invalid report type for payment category: " + reportType);
                    }
                    break;

                case "maintenance":
                    switch (reportType) {
                        case "maintenance_schedule":
                            reportTitle = "MAINTENANCE - SCHEDULE";
                            StringBuilder scheduleQuery = new StringBuilder(
                                    "SELECT m.maintenanceID, m.vehicleID, v.model, m.maintenanceDate, m.maintenanceDescription, m.maintenanceStatus "
                                    + "FROM vehiclemaintenance m "
                                    + "JOIN vehicles v ON m.vehicleID = v.vehicleID "
                                    + "WHERE m.maintenanceDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (maintenanceStatus != null && !maintenanceStatus.isEmpty()) {
                                scheduleQuery.append("AND m.maintenanceStatus = ? ");
                                params.add(maintenanceStatus);
                            }
                            if (vehicleId != null && !vehicleId.isEmpty()) {
                                scheduleQuery.append("AND m.vehicleID = ? ");
                                params.add(vehicleId);
                            }
                            query = scheduleQuery.toString();
                            headers.put("maintenanceID", "Maintenance ID");
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Vehicle Model");
                            headers.put("maintenanceDate", "Maintenance Date");
                            headers.put("maintenanceDescription", "Description");
                            headers.put("maintenanceStatus", "Status");
                            break;

                        case "maintenance_history":
                            reportTitle = "MAINTENANCE - HISTORY";
                            StringBuilder historyQuery = new StringBuilder(
                                    "SELECT m.maintenanceID, m.vehicleID, v.model, m.maintenanceDate, m.maintenanceDescription, m.maintenanceCost, m.maintenanceStatus "
                                    + "FROM vehiclemaintenance m "
                                    + "JOIN vehicles v ON m.vehicleID = v.vehicleID "
                                    + "WHERE m.maintenanceDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (maintenanceStatus != null && !maintenanceStatus.isEmpty()) {
                                historyQuery.append("AND m.maintenanceStatus = ? ");
                                params.add(maintenanceStatus);
                            }
                            if (vehicleId != null && !vehicleId.isEmpty()) {
                                historyQuery.append("AND m.vehicleID = ? ");
                                params.add(vehicleId);
                            }
                            query = historyQuery.toString();
                            headers.put("maintenanceID", "Maintenance ID");
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Vehicle Model");
                            headers.put("maintenanceDate", "Maintenance Date");
                            headers.put("maintenanceDescription", "Description");
                            headers.put("maintenanceCost", "Cost");
                            headers.put("maintenanceStatus", "Status");
                            break;

                        case "cost_analysis":
                            reportTitle = "MAINTENANCE - COST ANALYSIS";
                            StringBuilder costQuery = new StringBuilder(
                                    "SELECT m.vehicleID, v.model, SUM(m.maintenanceCost) AS totalCost, COUNT(m.maintenanceID) AS maintenanceCount "
                                    + "FROM vehiclemaintenance m "
                                    + "JOIN vehicles v ON m.vehicleID = v.vehicleID "
                                    + "WHERE m.maintenanceDate BETWEEN ? AND ? ");
                            params.add(start.toString());
                            params.add(end.toString());
                            if (maintenanceStatus != null && !maintenanceStatus.isEmpty()) {
                                costQuery.append("AND m.maintenanceStatus = ? ");
                                params.add(maintenanceStatus);
                            }
                            if (vehicleId != null && !vehicleId.isEmpty()) {
                                costQuery.append("AND m.vehicleID = ? ");
                                params.add(vehicleId);
                            }
                            costQuery.append("GROUP BY m.vehicleID, v.model");
                            query = costQuery.toString();
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Vehicle Model");
                            headers.put("totalCost", "Total Cost");
                            headers.put("maintenanceCount", "Maintenance Count");
                            break;

                        default:
                            throw new IllegalArgumentException("Invalid report type for maintenance category: " + reportType);
                    }
                    break;

                case "rental":
                    switch (reportType) {
                        case "detailed_rentals":
                            reportTitle = "RENTAL - DETAILED RENTALS";
                            query = "SELECT b.bookingID, bv.vehicleID, v.model, b.clientID, c.name AS clientName, "
                                    + "b.startDate, b.endDate, b.totalCost "
                                    + "FROM booking b "
                                    + "JOIN bookingvehicle bv ON b.bookingID = bv.bookingID "
                                    + "JOIN vehicles v ON bv.vehicleID = v.vehicleID "
                                    + "JOIN client c ON b.clientID = c.clientID "
                                    + "WHERE b.startDate BETWEEN ? AND ?";
                            params.add(start.toString());
                            params.add(end.toString());
                            headers.put("bookingID", "Booking ID");
                            headers.put("vehicleID", "Vehicle ID");
                            headers.put("model", "Vehicle Model");
                            headers.put("clientID", "Client ID");
                            headers.put("clientName", "Client Name");
                            headers.put("startDate", "Start Date");
                            headers.put("endDate", "End Date");
                            headers.put("totalCost", "Total Cost");
                            break;

                        case "revenue_summary":
                            reportTitle = "RENTAL - REVENUE SUMMARY";
                            query = "SELECT DATE(b.startDate) AS bookingDay, SUM(b.totalCost) AS totalRevenue "
                                    + "FROM booking b "
                                    + "WHERE b.startDate BETWEEN ? AND ? "
                                    + "GROUP BY DATE(b.startDate)";
                            params.add(start.toString());
                            params.add(end.toString());
                            headers.put("bookingDay", "Booking Day");
                            headers.put("totalRevenue", "Total Revenue");
                            break;

                        default:
                            throw new IllegalArgumentException("Invalid report type for rental category: " + reportType);
                    }
                    break;

                default:
                    throw new IllegalArgumentException("Invalid report category: " + reportCategory);
            }

            // Log the query and parameters
            LOGGER.log(Level.INFO, "Executing query: {0}", query);
            LOGGER.log(Level.INFO, "Query parameters: {0}", params);

            // Execute query and collect results
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                for (int i = 0; i < params.size(); i++) {
                    stmt.setObject(i + 1, params.get(i));
                }

                try (ResultSet rs = stmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        for (String column : headers.keySet()) {
                            try {
                                Object value = rs.getObject(column);
                                if (column.equals("availability")) {
                                    LOGGER.log(Level.FINE, "Processing availability field. Value type: {0}",
                                            (value != null) ? value.getClass().getName() : "null");
                                    if (value == null) {
                                        value = "Unknown";
                                    } else if (value instanceof Boolean) {
                                        value = ((Boolean) value) ? "Available" : "Not Available";
                                    } else if (value instanceof Integer) {
                                        value = ((Integer) value == 1) ? "Available" : "Not Available";
                                    } else if (value instanceof Number) {
                                        value = ((Number) value).intValue() == 1 ? "Available" : "Not Available";
                                    } else {
                                        LOGGER.log(Level.WARNING, "Unexpected availability value type: {0}",
                                                value.getClass().getName());
                                        value = "Invalid";
                                    }
                                }
                                row.put(column, value);
                            } catch (SQLException e) {
                                LOGGER.log(Level.WARNING, "Error retrieving column {0}: {1}",
                                        new Object[]{column, e.getMessage()});
                                row.put(column, "Error");
                            }
                        }
                        results.add(row);
                    }
                }
            }

            // Log the number of results
            LOGGER.log(Level.INFO, "Query executed successfully. Number of results: {0}", results.size());

            // Create report result
            Map<String, Object> summaryStats = calculateSummaryStats(reportCategory, reportType, results);
            List<String> conclusions = generateConclusions(reportCategory, reportType, results, summaryStats);
            return new ReportResult(reportTitle, headers, results, summaryStats, conclusions);

        } finally {
            if (conn != null) {
                LOGGER.log(Level.INFO, "Closing database connection...");
                DBConnection.closeConnection(conn);
                LOGGER.log(Level.INFO, "Database connection closed successfully.");
            }
        }
    }
}
