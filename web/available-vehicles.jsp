<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
        <title>TggEzCar - Available Vehicles</title>

        <!-- WOW & Custom CSS already included via header -->
        <style>
            :root {
                --primary: #D81324;
                --secondary: #0B2154;
                --light: #F2F2F2;
                --dark: #111111;
                --border-radius: 8px;
                --transition: all 0.3s ease;
            }

            body {
                font-family: 'Ubuntu', sans-serif;
                background: #f8f9fa;
            }

            .search-container {
                max-width: 600px;
                margin: 2rem auto 1rem;
            }

            .search-input {
                width: 100%;
                padding: 0.75rem 1rem;
                border: 1px solid #ced4da;
                border-radius: var(--border-radius);
                font-size: 1rem;
                transition: var(--transition);
            }

            .search-input:focus {
                border-color: var(--primary);
                box-shadow: 0 0 0 0.2rem rgba(216, 19, 36, 0.15);
                outline: none;
                background-color: #fff;
            }

            .filter-options {
                display: flex;
                flex-wrap: wrap;
                justify-content: center;
                gap: 0.5rem;
                margin-bottom: 2rem;
            }

            .filter-btn {
                padding: 0.5rem 1.25rem;
                border: 2px solid var(--primary);
                background-color: transparent;
                color: var(--primary);
                border-radius: var(--border-radius);
                font-weight: 600;
                font-family: 'Barlow', sans-serif;
                text-transform: uppercase;
                transition: var(--transition);
            }

            .filter-btn:hover,
            .filter-btn.active {
                background-color: var(--primary);
                color: #fff;
            }

            .vehicle-container {
                display: grid;
                grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
                gap: 2rem;
            }

            .vehicle-card {
                background-color: #fff;
                border: 1px solid rgba(0,0,0,0.05);
                border-radius: var(--border-radius);
                box-shadow: 0 2px 10px rgba(0,0,0,0.05);
                transition: var(--transition);
            }

            .vehicle-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 0 20px rgba(0,0,0,0.1);
            }

            .main-image {
                width: 100%;
                height: 200px;
                object-fit: cover;
                border-top-left-radius: var(--border-radius);
                border-top-right-radius: var(--border-radius);
            }

            .image-placeholder {
                width: 100%;
                height: 200px;
                display: flex;
                flex-direction: column;
                justify-content: center;
                align-items: center;
                background-color: #f8f9fa;
                border-top-left-radius: var(--border-radius);
                border-top-right-radius: var(--border-radius);
                color: #6c757d;
                font-size: 0.9rem;
            }

            .image-placeholder i {
                font-size: 2rem;
                margin-bottom: 0.5rem;
            }

            .vehicle-card-content {
                padding: 1.25rem;
            }

            .vehicle-card h4 {
                font-size: 1.2rem;
                font-family: 'Barlow', sans-serif;
                font-weight: 700;
                margin-bottom: 0.75rem;
            }

            .vehicle-card p {
                font-size: 0.95rem;
                margin-bottom: 0.5rem;
                color: var(--secondary);
            }

            .vehicle-card strong {
                color: var(--dark);
            }

            .book-btn {
                display: inline-block;
                width: 100%;
                padding: 0.75rem;
                margin-top: 1rem;
                background-color: var(--primary);
                color: white;
                font-weight: 600;
                text-align: center;
                text-decoration: none;
                border-radius: var(--border-radius);
                text-transform: uppercase;
                font-family: 'Barlow', sans-serif;
                transition: var(--transition);
            }

            .book-btn:hover {
                background-color: #b30f1d;
                transform: translateY(-2px);
            }

            .error-message {
                color: #dc3545;
                text-align: center;
                padding: 1rem;
                background-color: rgba(220, 53, 69, 0.1);
                border-radius: var(--border-radius);
                margin-bottom: 2rem;
            }

            @media (max-width: 768px) {
                .vehicle-container {
                    grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
                }

                .filter-btn {
                    font-size: 0.9rem;
                    padding: 0.4rem 1rem;
                }
            }
        </style>
    </head>
    <body>

        <!-- Search & Filter Start -->
        <div class="container py-5">
            <div class="search-container">
                <input type="text" id="searchBar" class="search-input" placeholder="Search vehicles by brand, model, or category...">
            </div>

            <div class="filter-options">
                <button class="filter-btn active" data-category="all">All Vehicles</button>
                <button class="filter-btn" data-category="Hatchback">Hatchback</button>
                <button class="filter-btn" data-category="Sedan">Sedan</button>
                <button class="filter-btn" data-category="SUV">SUV</button>
                <button class="filter-btn" data-category="Van">Van</button>
                <button class="filter-btn" data-category="Truck">Truck</button>
            </div>

            <!-- Vehicle Grid -->
            <div class="vehicle-container">
                <%
                    Connection conn = null;
                    try {
                        conn = DBConnection.getConnection();
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT * FROM vehicles WHERE availability = 1 and isDeleted = 0 ORDER BY category");

                        while (rs.next()) {
                            String category = rs.getString("category");
                            String vehicleImagePath = rs.getString("vehicleImagePath");
                            String brand = rs.getString("brand");
                            String model = rs.getString("model");
                            String fuelType = rs.getString("fuelType");
                            String transmission = rs.getString("transmissionType");
                            int mileage = rs.getInt("mileage");
                            double ratePerDay = rs.getDouble("ratePerDay");
                            int vehicleID = rs.getInt("vehicleID");
                %>
                <div class="vehicle-card" data-category="<%= category%>">
                    <% if (vehicleImagePath != null && !vehicleImagePath.isEmpty()) {%>
                    <img src="${pageContext.request.contextPath}/<%= vehicleImagePath%>" 
                         alt="<%= brand%> <%= model%>" 
                         class="main-image">
                    <% } else { %>
                    <div class="image-placeholder">
                        <i class="fas fa-car"></i>
                        <p class="text-muted">No image available</p>
                    </div>
                    <% }%>
                    <div class="vehicle-card-content">
                        <h4><%= brand%> <%= model%></h4>
                        <dl class="vehicle-details row g-2">
                            <dt class="col-5"><i class="fas fa-road me-1"></i>Mileage:</dt>
                            <dd class="col-7"><%= mileage%> km</dd>
                            <dt class="col-5"><i class="fas fa-tag me-1"></i>Rate/Day:</dt>
                            <dd class="col-7">RM <%= String.format("%.2f", ratePerDay)%></dd>
                            <dt class="col-5"><i class="fas fa-gas-pump me-1"></i>Fuel Type:</dt>
                            <dd class="col-7"><%= fuelType%></dd>
                            <dt class="col-5"><i class="fas fa-cogs me-1"></i>Transmission:</dt>
                            <dd class="col-7"><%= transmission%></dd>
                        </dl>
                        <a href="vehicleDetails.jsp?vehicleID=<%= vehicleID%>" class="book-btn">Book Now</a>
                    </div>
                </div>
                <%
                    }
                } catch (Exception e) {
                %>
                <div class="error-message w-100">
                    <i class="fas fa-exclamation-circle me-2"></i>Error loading vehicles: <%= e.getMessage()%>
                </div>
                <%
                    } finally {
                        if (conn != null) try {
                            conn.close();
                        } catch (Exception ignored) {
                        }
                    }
                %>
            </div>
        </div>

        <jsp:include page="client-footer.jsp" />

        <!-- JS Script -->
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                const searchBar = document.getElementById('searchBar');
                const filterBtns = document.querySelectorAll('.filter-btn');
                const vehicleCards = document.querySelectorAll('.vehicle-card');

                searchBar.addEventListener('input', function () {
                    const term = this.value.toLowerCase();
                    vehicleCards.forEach(card => {
                        const content = card.textContent.toLowerCase();
                        card.style.display = content.includes(term) ? 'block' : 'none';
                    });
                });

                filterBtns.forEach(btn => {
                    btn.addEventListener('click', function () {
                        const category = this.dataset.category;
                        filterBtns.forEach(b => b.classList.remove('active'));
                        this.classList.add('active');

                        vehicleCards.forEach(card => {
                            const match = card.dataset.category === category || category === 'all';
                            card.style.display = match ? 'block' : 'none';
                        });
                    });
                });
            });
        </script>
    </body>
</html>