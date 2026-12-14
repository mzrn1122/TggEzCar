<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.sql.*, java.time.LocalDate" %>
<%@ page import="com.vehiclerental.db.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <jsp:include page="client-header.jsp" />
    <title>TggEzCar - Payment</title>
    <style>
        :root {
            --primary: #D81324;
            --secondary: #0B2154;
            --light: #F2F2F2;
            --dark: #111111;
            --border-radius: 8px;
            --box-shadow: 0 0 15px rgba(0,0,0,0.05);
            --transition: all 0.3s ease;
        }

        body {
            font-family: 'DM Sans', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e4e8eb 100%);
            min-height: 100vh;
        }

        .payment-container {
            max-width: 800px;
            margin: 2rem auto;
            padding: 2.5rem;
            background-color: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            text-align: center;
        }

        .payment-container h2 {
            font-size: 2.2rem;
            font-weight: 700;
            color: var(--dark);
            margin-bottom: 2rem;
            border-bottom: 2px solid var(--light);
            padding-bottom: 1rem;
            display: inline-block; /* To make border-bottom fit text */
        }

        .payment-form {
            margin-top: 2rem;
            text-align: left;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        label {
            display: block;
            margin-bottom: 0.6rem;
            color: var(--dark);
            font-weight: 500;
            font-size: 1.05rem;
        }

        input[type="text"],
        input[type="file"],
        select {
            width: 100%;
            padding: 0.8rem;
            border: 2px solid #e9ecef;
            border-radius: var(--border-radius);
            font-size: 1rem;
            transition: var(--transition);
            background-color: var(--light);
            box-sizing: border-box; /* Ensures padding doesn't increase width */
        }

        input[type="text"]:focus,
        input[type="file"]:focus,
        select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 0.2rem rgba(216, 19, 36, 0.15);
            outline: none;
            background-color: #fff;
        }

        select {
            appearance: none; /* Remove default select arrow */
            -webkit-appearance: none;
            -moz-appearance: none;
            background-image: url('data:image/svg+xml;charset=US-ASCII,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20width%3D%22292.4%22%20height%3D%22292.4%22%3E%3Cpath%20fill%3D%22%23000000%22%20d%3D%22M287%2069.4a17.6%2017.6%200%200%200-13-5.4H18.4c-6.5%200-12.3%203.2-16.1%208.1-3.7%204.9-3.4%2011.2.7%2015.6l138.3%20163.5c4.1%204.9%2010.2%207.7%2016.4%207.7s12.3-2.8%2016.4-7.7l138.4-163.5c4.1-4.4%204.4-10.6.7-15.6z%22%2F%3E%3C%2Fsvg%3E');
            background-repeat: no-repeat;
            background-position: right 0.7em top 50%, 0 0;
            background-size: 0.65em auto, 100%;
        }

        .submit-btn {
            display: inline-block;
            width: 100%;
            padding: 1rem;
            margin-top: 2rem;
            background-color: var(--primary);
            color: white;
            text-align: center;
            text-decoration: none;
            border-radius: var(--border-radius);
            font-weight: 500;
            text-transform: uppercase;
            transition: var(--transition);
            border: none;
            cursor: pointer;
        }

        .submit-btn:hover {
            background-color: #b30f1d;
            color: white;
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
        }

        @media (max-width: 768px) {
            .payment-container {
                padding: 1.5rem;
                margin: 1rem;
            }

            .payment-container h2 {
                font-size: 1.8rem;
            }
        }
    </style>
</head>
<body>
    <div class="payment-container">
        <h2>Payment Page</h2>

        <form action="processPayment.jsp" method="post" enctype="multipart/form-data" class="payment-form">
            <input type="hidden" name="clientID" value="<%= request.getParameter("clientID") %>">
            <input type="hidden" name="bookingID" value="<%= request.getParameter("bookingID") %>">
            <input type="hidden" name="totalCost" value="<%= request.getParameter("totalCost") %>">

            <div class="form-group">
                <label for="paymentMethod">Select Payment Method:</label>
                <select id="paymentMethod" name="paymentMethod" required onchange="togglePaymentFields()">
                    <option value="">Select...</option>
                    <option value="credit_card">Credit Card</option>
                    <option value="cash">Cash</option>
                    <option value="bank_transfer">Online Bank Transfer</option>
                </select>
            </div>

            <div id="creditCardDetails" style="display: none;">
                <div class="form-group">
                    <label for="cardName">Cardholder Name:</label>
                    <input type="text" id="cardName" name="cardName" placeholder="John Doe">
                </div>

                <div class="form-group">
                    <label for="cardNumber">Card Number:</label>
                    <input type="text" id="cardNumber" name="cardNumber" placeholder="1234 5678 9012 3456">
                </div>

                <div class="form-group">
                    <label for="cardExpiry">Expiry Date:</label>
                    <input type="text" id="cardExpiry" name="cardExpiry" placeholder="MM/YY">
                </div>

                <div class="form-group">
                    <label for="cardCVV">CVV:</label>
                    <input type="text" id="cardCVV" name="cardCVV" placeholder="123">
                </div>
            </div>

            <div id="bankTransferDetails" style="display: none;">
                <div class="form-group">
                    <label for="receiptFile">Upload Payment Receipt:</label>
                    <input type="file" id="receiptFile" name="receiptFile" accept="image/*,application/pdf">
                </div>
            </div>

            <button type="submit" class="submit-btn">Submit Payment</button>
        </form>
    </div>

    <jsp:include page="client-footer.jsp" />

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            togglePaymentFields(); // Call on load to hide sections if no option is selected
        });

        function togglePaymentFields() {
            var method = document.getElementById("paymentMethod").value;
            document.getElementById("creditCardDetails").style.display = (method === "credit_card") ? "block" : "none";
            document.getElementById("bankTransferDetails").style.display = (method === "bank_transfer") ? "block" : "none";

            // Clear inputs when hiding sections
            const creditCardInputs = document.querySelectorAll('#creditCardDetails input');
            creditCardInputs.forEach(input => {
                if (input.type !== 'hidden') input.value = '';
            });
            const bankTransferInput = document.getElementById('receiptFile');
            if (bankTransferInput) bankTransferInput.value = '';
        }
    </script>
</body>
</html> 