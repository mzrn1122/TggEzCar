<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.vehiclerental.db.DBOperation"%>
<%@ page import="com.vehiclerental.db.Client" %>
<%@ page import="com.vehiclerental.db.User" %>

<%
    // Get user and client data from session
    Client client = (Client) session.getAttribute("client");

    if (client == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    // Get client data from database
    DBOperation dbo = new DBOperation();
    client = dbo.getClientDataByClientID(client.getClientID());

    // Assign to variables
    String clientID = client.getClientID();
    String clientName = client.getName();
    String clientEmail = client.getEmail();
    String clientPhone = client.getPhoneNumber();
    String clientAddress = client.getAddress();
    String profileImagePath = client.getProfileImagePath() != null && !client.getProfileImagePath().isEmpty()
                ? client.getProfileImagePath()
                : "images/profile/default_profile.jpg";

    // Check if in edit mode
    boolean isEditing = "true".equals(request.getParameter("edit"));
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <jsp:include page="client-header.jsp" />
    <link rel="stylesheet" href="css/profile.css">
</head>
<body>
    <!-- Hero Section -->
    <section class="profile-hero">
        <div class="container">
            <h1>My Account</h1>
            <p>Manage your profile and personal information</p>
        </div>
    </section>

    <!-- Main Content -->
    <main class="container">
        <div class="profile-card">
            <!-- Profile Avatar -->
            <div class="profile-avatar">
                <img src="<%= request.getContextPath()%>/<%= profileImagePath%>" alt="Profile Image" id="profilePreview">
                <% if (isEditing) { %>
                    <div class="profile-avatar-overlay" onclick="document.getElementById('profilePicture').click()">
                        <i class="bi bi-camera-fill"></i>
                        <span>Change Photo</span>
                    </div>
                <% } %>
            </div>

            <!-- Profile Header -->
            <div class="profile-header">
                <h2><%= clientName%></h2>
                <p>Member since <%= java.time.LocalDate.now().getYear()%></p>
            </div>

            <% if (!isEditing) { %>
                <!-- View Mode -->
                <div class="profile-info">
                    <div class="profile-info-item">
                        <i class="bi bi-person-badge"></i>
                        <strong>ID:</strong>
                        <span><%= clientID%></span>
                    </div>
                    <div class="profile-info-item">
                        <i class="bi bi-person-fill"></i>
                        <strong>Name:</strong>
                        <span><%= clientName%></span>
                    </div>
                    <div class="profile-info-item">
                        <i class="bi bi-envelope-fill"></i>
                        <strong>Email:</strong>
                        <span><%= clientEmail%></span>
                    </div>
                    <div class="profile-info-item">
                        <i class="bi bi-telephone-fill"></i>
                        <strong>Phone:</strong>
                        <span><%= clientPhone != null ? clientPhone : "Not provided"%></span>
                    </div>
                    <div class="profile-info-item">
                        <i class="bi bi-geo-alt-fill"></i>
                        <strong>Address:</strong>
                        <span><%= clientAddress != null ? clientAddress : "Not provided"%></span>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="button-group">
                    <a href="profile.jsp?edit=true" class="btn btn-primary">
                        <i class="bi bi-pencil-square edit-icon"></i>Edit Profile
                    </a>
                </div>
            <% } else { %>
                <!-- Edit Mode -->
                <form action="<%= request.getContextPath()%>/ClientProfileUpdate" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="clientID" value="<%= clientID%>">
                    
                    <!-- Profile Picture Upload -->
                    <div class="profile-picture-actions">
                        <input type="file" class="profile-picture-input" id="profilePicture" name="profilePicture" accept="image/*" onchange="previewImage(this)" style="display: none;">
                        <div class="profile-picture-info">
                            <small class="form-text text-muted">Recommended size: 300x300 pixels. Max file size: 2MB</small>
                            <button type="button" class="btn btn-outline-secondary btn-sm mt-2" onclick="resetProfilePicture()">
                                <i class="bi bi-arrow-counterclockwise"></i> Reset
                            </button>
                        </div>
                    </div>

                    <!-- Form Fields -->
                    <div class="mb-4">
                        <label for="name" class="form-label">Name</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-person-fill"></i></span>
                            <input type="text" class="form-control" id="name" name="name" value="<%= clientName%>" required>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label for="email" class="form-label">Email</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-envelope-fill"></i></span>
                            <input type="email" class="form-control" id="email" name="email" value="<%= clientEmail%>" required>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label for="phone" class="form-label">Phone</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-telephone-fill"></i></span>
                            <input type="tel" class="form-control" id="phone" name="phone" value="<%= clientPhone != null ? clientPhone : ""%>" placeholder="Enter your phone number">
                        </div>
                    </div>

                    <div class="mb-4">
                        <label for="address" class="form-label">Address</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-geo-alt-fill"></i></span>
                            <textarea class="form-control" id="address" name="address" rows="3" placeholder="Enter your address"><%= clientAddress != null ? clientAddress : ""%></textarea>
                        </div>
                    </div>

                    <!-- Form Actions -->
                    <div class="button-group">
                        <button type="submit" class="btn btn-primary">
                            <i class="bi bi-check-lg edit-icon"></i>Save Changes
                        </button>
                        <a href="profile.jsp" class="btn btn-secondary">
                            <i class="bi bi-x-lg edit-icon"></i>Cancel
                        </a>
                    </div>
                </form>
            <% } %>
        </div>
    </main>

    <jsp:include page="client-footer.jsp" />

    <!-- JavaScript -->
    <script>
        function previewImage(input) {
            if (input.files && input.files[0]) {
                const file = input.files[0];
                // Check file size (2MB limit)
                if (file.size > 2 * 1024 * 1024) {
                    alert('File size exceeds 2MB limit');
                    resetProfilePicture();
                    return;
                }
                // Check file type
                if (!file.type.startsWith('image/')) {
                    alert('Please select an image file');
                    resetProfilePicture();
                    return;
                }
                const reader = new FileReader();
                reader.onload = function(e) {
                    document.getElementById('profilePreview').src = e.target.result;
                }
                reader.readAsDataURL(file);
            }
        }

        function resetProfilePicture() {
            document.getElementById('profilePicture').value = '';
            document.getElementById('profilePreview').src = '<%= request.getContextPath()%>/<%= profileImagePath%>';
        }
    </script>
</body>
</html>