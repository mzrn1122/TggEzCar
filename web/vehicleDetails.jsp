<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>

<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
        <title>TggEzCar - Vehicle Details</title>

        <style>
            :root {
                --primary: #D81324;
                --secondary: #0B2154;
                --light: #F2F2F2;
                --dark: #111111;
                --border-radius: 8px;
                --box-shadow: 0 2px 10px rgba(0,0,0,0.05);
                --transition: all 0.3s ease;
            }

            body {
                font-family: 'Ubuntu', sans-serif;
                background-color: #f8f9fa;
                min-height: 100vh;
                margin: 0;
                padding: 0;
            }

            .vehicle-details {
                max-width: 1200px;
                margin: 2rem auto;
                padding: 2rem;
                background-color: #fff;
                border: 1px solid rgba(0,0,0,0.05);
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 2rem;
                transition: var(--transition);
            }

            .vehicle-details:hover {
                box-shadow: 0 0 20px rgba(0,0,0,0.1);
            }

            .vehicle-image-container {
                width: 100%;
                height: 400px;
                overflow: hidden;
                border-radius: var(--border-radius);
                box-shadow: var(--box-shadow);
            }

            .vehicle-image-container img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                transition: var(--transition);
            }

            .vehicle-image-container img:hover {
                transform: scale(1.05);
            }

            .vehicle-info {
                padding: 1rem;
            }

            .vehicle-info h3 {
                font-family: 'Barlow', sans-serif;
                font-size: 2rem;
                font-weight: 700;
                color: var(--dark);
                margin-bottom: 1.5rem;
                border-bottom: 2px solid var(--light);
                padding-bottom: 0.5rem;
            }

            .vehicle-info p {
                font-size: 1.1rem;
                color: var(--secondary);
                margin-bottom: 1rem;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }

            .vehicle-info strong {
                color: var(--dark);
                min-width: 150px;
                font-weight: 600;
                font-family: 'Barlow', sans-serif;
            }

            .book-btn {
                display: inline-block;
                width: 100%;
                padding: 0.75rem;
                margin-top: 2rem;
                background-color: var(--primary);
                color: #fff;
                text-align: center;
                text-decoration: none;
                border-radius: var(--border-radius);
                font-weight: 600;
                font-family: 'Barlow', sans-serif;
                text-transform: uppercase;
                transition: var(--transition);
                border: none;
            }

            .book-btn:hover {
                background-color: #b30f1d;
                transform: translateY(-2px);
                box-shadow: 0 4px 6px rgba(216, 19, 36, 0.2);
            }

            .error-message {
                color: #dc3545;
                text-align: center;
                padding: 1rem;
                margin: 1rem 0;
                background-color: rgba(220, 53, 69, 0.1);
                border: 1px solid rgba(220, 53, 69, 0.2);
                border-radius: var(--border-radius);
                font-family: 'Barlow', sans-serif;
            }

            @media (max-width: 768px) {
                .vehicle-details {
                    grid-template-columns: 1fr;
                    padding: 1rem;
                    margin: 1rem;
                }

                .vehicle-image-container {
                    height: 300px;
                }

                .vehicle-info h3 {
                    font-size: 1.5rem;
                }

                .vehicle-info p {
                    font-size: 1rem;
                }

                .book-btn {
                    font-size: 0.9rem;
                    padding: 0.6rem;
                }
            }
        </style>
    </head>
    <body>
        <div class="vehicle-details">
            <%
                Connection conn = null;
                try {
                    conn = DBConnection.getConnection();
                    String vehicleID = request.getParameter("vehicleID");

                    PreparedStatement stmt = conn.prepareStatement("SELECT * FROM vehicles WHERE vehicleID = ?");
                    stmt.setInt(1, Integer.parseInt(vehicleID));
                    ResultSet rs = stmt.executeQuery();

                    if (rs.next()) {
            %>
            <div class="vehicle-image-container">
                <img src="<%= rs.getString("vehicleImagePath")%>" alt="<%= rs.getString("brand")%> <%= rs.getString("model")%>">
            </div>
            <div class="vehicle-info">
                <h3><%= rs.getString("brand")%> <%= rs.getString("model")%></h3>
                <p><strong>Category:</strong> <%= rs.getString("category")%></p>
                <p><strong>Manufacturing Year:</strong> <%= rs.getInt("manufacturingYear")%></p>
                <p><strong>Fuel Type:</strong> <%= rs.getString("fuelType")%></p>
                <p><strong>Transmission Type:</strong> <%= rs.getString("transmissionType")%></p>
                <p><strong>Mileage:</strong> <%= rs.getInt("mileage")%> km</p>
                <p><strong>Rate Per Day:</strong> RM <%= String.format("%.2f", rs.getDouble("ratePerDay"))%></p>
                <p><strong>Registration No:</strong> <%= rs.getString("registrationNo")%></p>
                <a href="booking.jsp?vehicleID=<%= rs.getInt("vehicleID")%>" class="book-btn">Book Now</a>
            </div>
            <%
            } else {
            %>
            <div class="error-message">
                <i class="fas fa-exclamation-circle"></i> Vehicle not found.
            </div>
            <%
                }
            } catch (Exception e) {
            %>
            <div class="error-message">
                <i class="fas fa-exclamation-circle"></i> Error fetching vehicle details: <%= e.getMessage()%>
            </div>
            <%
                } finally {
                    if (conn != null) {
                        try {
                            conn.close();
                        } catch (Exception ignore) {
                        }
                    }
                }
            %>
        </div>

        <jsp:include page="client-footer.jsp" />
    </body>
</html>