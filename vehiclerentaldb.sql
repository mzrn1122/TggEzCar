-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3307
-- Generation Time: Jun 16, 2025 at 03:49 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `vehiclerentaldb`
--

-- --------------------------------------------------------

--
-- Table structure for table `administrator`
--

CREATE TABLE `administrator` (
  `adminID` int(11) NOT NULL,
  `userID` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phoneNumber` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `isDeleted` tinyint(1) DEFAULT 0,
  `profileImagePath` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `administrator`
--

INSERT INTO `administrator` (`adminID`, `userID`, `name`, `email`, `phoneNumber`, `status`, `isDeleted`, `profileImagePath`) VALUES
(3000, 1014, 'Ali bin Ismail Ahmad', 'admin_ali@admin.com', '01309874118', 'active', 0, '/images/profile/1749952599145_315.jpg'),
(3001, 1015, 'Tan Mei Ling', 'tan.admin@carrental.com.my', '0101914575', 'active', 0, 'images/profile/default_profile.jpg'),
(3002, 1016, 'Kavitha Rajan', 'kavitha.admin@carrental.com.my', '0176505778', 'active', 0, 'images/profile/default_profile.jpg'),
(3003, 1017, 'Raj Kumar', 'raj.admin@carrental.com.my', '0188768827', 'active', 0, 'images/profile/default_profile.jpg'),
(3004, 1018, 'Lee Chin', 'lee.admin@carrental.com.my', '0165850159', 'active', 0, 'images/profile/default_profile.jpg'),
(3005, 1028, 'Muhammad Naim Najmi', 'admin_najmi@email.com', '0120000001', 'non active', 0, '/images/profile/1749374579764_247.jpg');

-- --------------------------------------------------------

--
-- Table structure for table `booking`
--

CREATE TABLE `booking` (
  `bookingID` int(11) NOT NULL,
  `clientID` int(11) NOT NULL,
  `bookingDate` date NOT NULL,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  `actualReturnDate` date DEFAULT NULL,
  `totalCost` decimal(10,2) DEFAULT NULL,
  `bookingStatus` varchar(50) DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `booking`
--

INSERT INTO `booking` (`bookingID`, `clientID`, `bookingDate`, `startDate`, `endDate`, `actualReturnDate`, `totalCost`, `bookingStatus`, `createdBy`) VALUES
(1, 2000, '2024-03-15', '2024-03-20', '2024-03-25', NULL, 600.00, 'Confirmed', 3000),
(2, 2001, '2024-03-17', '2024-03-22', '2024-03-27', NULL, 900.00, 'Confirmed', 3001),
(3, 2002, '2024-03-18', '2024-03-23', '2024-03-26', NULL, 750.00, 'Confirmed', 3002),
(4, 2003, '2024-04-01', '2024-04-10', '2024-04-15', NULL, 1000.00, 'Confirmed', 3000),
(5, 2004, '2024-04-02', '2024-04-09', '2024-04-16', NULL, 1400.00, 'Confirmed', 3001),
(6, 2005, '2024-05-25', '2024-06-01', '2024-06-07', NULL, 1140.00, 'Pending', NULL),
(7, 2006, '2024-05-26', '2024-06-02', '2024-06-05', NULL, 570.00, 'Pending', NULL),
(8, 2000, '2024-08-15', '2024-08-29', '2024-09-02', NULL, 800.00, 'Pending', NULL),
(9, 2002, '2024-04-05', '2024-04-20', '2024-04-22', NULL, 460.00, 'Cancelled', 3002),
(10, 2007, '2024-03-20', '2024-03-25', '2024-03-30', NULL, 650.00, 'Confirmed', 3003),
(11, 2008, '2024-03-22', '2024-03-27', '2024-04-01', NULL, 950.00, 'Confirmed', 3004),
(12, 2009, '2024-04-03', '2024-04-12', '2024-04-17', NULL, 1100.00, 'Confirmed', 3000),
(13, 2010, '2024-04-04', '2024-04-11', '2024-04-18', NULL, 1500.00, 'Confirmed', 3001),
(14, 2011, '2024-05-27', '2024-06-03', '2024-06-08', NULL, 1200.00, 'Pending', NULL),
(15, 2012, '2024-05-28', '2024-06-04', '2024-06-06', NULL, 600.00, 'Pending', NULL),
(16, 2007, '2024-08-16', '2024-08-30', '2024-09-03', NULL, 800.00, 'Cancelled', NULL),
(17, 2008, '2024-04-06', '2024-04-21', '2024-04-23', NULL, 500.00, 'Cancelled', 3002),
(18, 2022, '2025-06-14', '2025-06-30', '2025-06-30', NULL, 250.00, 'Confirmed', 3000),
(19, 2019, '2025-06-14', '2025-06-25', '2025-06-27', NULL, 480.00, 'Completed', NULL),
(20, 2019, '2025-06-15', '2025-06-17', '2025-06-19', NULL, 480.00, 'Pending', NULL),
(21, 2019, '2025-06-15', '2025-06-15', '2025-06-16', NULL, 440.00, 'Confirmed', NULL),
(22, 2019, '2025-06-15', '2025-06-15', '2025-06-15', NULL, 280.00, 'Cancelled', NULL),
(23, 2019, '2025-06-15', '2025-06-20', '2025-06-20', NULL, 240.00, 'Cancelled', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `bookingvehicle`
--

CREATE TABLE `bookingvehicle` (
  `bookingID` int(11) NOT NULL,
  `vehicleID` int(11) NOT NULL,
  `assignedDate` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bookingvehicle`
--

INSERT INTO `bookingvehicle` (`bookingID`, `vehicleID`, `assignedDate`) VALUES
(1, 1, NULL),
(2, 3, NULL),
(3, 5, NULL),
(4, 7, NULL),
(5, 6, NULL),
(6, 9, NULL),
(7, 8, NULL),
(8, 2, NULL),
(9, 4, NULL),
(10, 11, NULL),
(11, 13, NULL),
(12, 15, NULL),
(13, 17, NULL),
(14, 16, NULL),
(15, 19, NULL),
(16, 18, NULL),
(17, 12, NULL),
(18, 17, '2025-06-14'),
(19, 15, '2025-06-14'),
(20, 20, '2025-06-15'),
(21, 11, '2025-06-15'),
(22, 14, '2025-06-15'),
(23, 20, '2025-06-15');

-- --------------------------------------------------------

--
-- Table structure for table `client`
--

CREATE TABLE `client` (
  `clientID` int(11) NOT NULL,
  `userID` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `phoneNumber` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `isDeleted` tinyint(1) DEFAULT 0,
  `profileImagePath` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client`
--

INSERT INTO `client` (`clientID`, `userID`, `name`, `address`, `phoneNumber`, `email`, `isDeleted`, `profileImagePath`) VALUES
(2000, 1000, 'Ahmad Zulkifli Abidin Hassan', 'No. 15, Jalan Setiawangsa 8, Taman Setiawangsa, 54200 Kuala Lumpur', '01234567090', 'ahmad.z@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2001, 1001, 'Nurul Huda Binti Hassan', 'A-12-3, Vista Komanwel, Bukit Jalil, 57000 Kuala Lumpur', '0176543210', 'nurul.h@yahoo.com', 0, 'images/profile/default_profile.jpg'),
(2002, 1002, 'Rajesh Kumar', '72, Jalan SS2/75, 47300 Petaling Jaya, Selangor', '0193847566', 'rajesh.k@hotmail.com', 0, 'images/profile/default_profile.jpg'),
(2003, 1003, 'Lee Ming Han', '25, Lorong Macalister, 10400 Georgetown, Penang', '0123456789', 'lee.mh@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2004, 1004, 'Sarah Tan Abdullah', 'No. 8, Jalan Puteri 5/7, Bandar Puteri, 47100 Puchong, Selangor', '0187654321', 'sarah.t@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2005, 1005, 'Aisyah Razak', 'Block C-5-12, Pantai Panorama, 59200 Kuala Lumpur', '0132657898', 'aisyah.r@yahoo.com', 0, 'images/profile/default_profile.jpg'),
(2006, 1006, 'John Lim', '123, Jalan Ampang, 50450 Kuala Lumpur', '0167890123', 'john.l@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2007, 1010, 'Farah Abdullah', 'Lot 5, Jalan Bukit Bintang, 55100 Kuala Lumpur', '0123456780', 'farah.a@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2008, 1011, 'Khalid Mohd', 'No. 10, Jalan Tun Razak, 50400 Kuala Lumpur', '0176543211', 'khalid.m@yahoo.com', 0, 'images/profile/default_profile.jpg'),
(2009, 1012, 'Mei Ling', '15, Jalan Ipoh, 51200 Kuala Lumpur', '0193847567', 'mei.l@hotmail.com', 0, 'images/profile/default_profile.jpg'),
(2010, 1013, 'Ravi Shankar', '20, Jalan Petaling, 50000 Kuala Lumpur', '0123456781', 'ravi.s@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2011, 1014, 'Siti Nor', '25, Jalan Ampang, 50450 Kuala Lumpur', '0187654322', 'siti.n@gmail.com', 0, 'images/profile/default_profile.jpg'),
(2012, 1015, 'Tan Wei', '30, Jalan Tun Perak, 50050 Kuala Lumpur', '0132657899', 'tan.w@yahoo.com', 0, 'images/profile/default_profile.jpg'),
(2019, 1024, 'Muhammad Naim Najmi', 'No. 18, Jalan Setiawangsa 8, Taman Setiawangsa, 54200 Kuala Lumpur', '0120000002', 'najmi_n@gmail.com', 0, '/images/profile/1749992133525_310.jpg'),
(2021, 1026, 'Muhammad Naim Najmi', 'No. 20, Jalan Setiawangsa 8, Taman Setiawangsa, 54200 Kuala Lumpur', '0120000003', 'naim.hazre@email.com.my', 0, '/images/profile/1749019513229_162.jpg'),
(2022, 1027, 'Mazrini Bot', 'No. 20, Jalan Setiawangsa 8, Taman Setiawangsa, 43950 Selangor', '0120000001', 'mazrini@email.com', 0, '/images/profile/1749021767436_976.jpg');

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

CREATE TABLE `payment` (
  `paymentID` int(11) NOT NULL,
  `bookingID` int(11) NOT NULL,
  `paymentType` varchar(50) DEFAULT NULL,
  `amount` decimal(10,2) DEFAULT NULL,
  `paymentStatus` varchar(50) DEFAULT NULL,
  `referenceNo` varchar(100) DEFAULT NULL,
  `paymentDate` date DEFAULT NULL,
  `invoiceNumber` varchar(100) DEFAULT NULL,
  `handledBy` int(11) DEFAULT NULL,
  `proofOfPayment` varchar(255) DEFAULT NULL,
  `isDeleted` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payment`
--

INSERT INTO `payment` (`paymentID`, `bookingID`, `paymentType`, `amount`, `paymentStatus`, `referenceNo`, `paymentDate`, `invoiceNumber`, `handledBy`, `proofOfPayment`, `isDeleted`) VALUES
(1, 1, 'Card', 600.00, 'Completed', 'REF123456789', '2024-03-15', 'INV-2024-001', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(2, 2, 'Card', 900.00, 'Completed', 'REF234567890', '2024-03-17', 'INV-2024-002', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(3, 3, 'Cash', 750.00, 'Completed', 'REF345678901', '2024-03-18', 'INV-2024-003', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(4, 4, 'Card', 1000.00, 'Completed', 'REF456789012', '2024-04-01', 'INV-2024-004', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(5, 5, 'Card', 1400.00, 'Completed', 'REF567890123', '2024-04-02', 'INV-2024-005', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(6, 6, 'Card', 1140.00, 'Pending', 'REF678901234', NULL, 'INV-2024-006', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(7, 7, 'Cash', 570.00, 'Pending', 'REF789012345', NULL, 'INV-2024-007', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(8, 8, 'Card', 800.00, 'Pending', 'REF890123456', NULL, 'INV-2024-008', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(9, 9, 'Card', 460.00, 'Failed', 'REF901234567', '2024-04-05', 'INV-2024-009', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(10, 10, 'Card', 650.00, 'Completed', 'REF123456790', '2024-03-20', 'INV-2024-010', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(11, 11, 'Card', 950.00, 'Completed', 'REF234567891', '2024-03-22', 'INV-2024-011', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(12, 12, 'Cash', 1100.00, 'Completed', 'REF345678902', '2024-04-03', 'INV-2024-012', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(13, 13, 'Card', 1500.00, 'Completed', 'REF456789013', '2024-04-04', 'INV-2024-013', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(14, 14, 'Card', 1200.00, 'Pending', 'REF567890124', NULL, 'INV-2024-014', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(15, 15, 'Cash', 600.00, 'Pending', 'REF678901235', NULL, 'INV-2024-015', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(16, 16, 'Bank Transfer', 800.00, 'Failed', 'REF789012346', NULL, 'INV-2024-016', 3000, 'user-upload/payments/20_1749959100449.pdf', 0),
(17, 17, 'Card', 500.00, 'Failed', 'REF890123457', '2024-04-06', 'INV-2024-017', NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(18, 18, 'Cash', 250.00, 'Completed', NULL, '2025-06-14', NULL, NULL, 'user-upload/payments/20_1749959100449.pdf', 0),
(19, 19, 'Credit Card', 480.00, 'Completed', NULL, '2025-06-15', 'INV-19-1749979013670', 3000, NULL, 0),
(20, 20, NULL, 480.00, 'Pending', NULL, '2025-06-15', 'INV-20-1749959100449', 3000, NULL, 0),
(21, 21, 'Bank Transfer', 440.00, 'Confirmed', NULL, '2025-06-15', 'INV-21-1749981677048', 3000, 'user-upload/payments/21_1749981677038.pdf', 0),
(22, 22, NULL, 280.00, 'Cancelled', NULL, NULL, NULL, NULL, NULL, 0),
(23, 23, 'Cash', 240.00, 'Cancelled', NULL, '2025-06-15', 'INV-23-1749979651329', 3000, NULL, 0);

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `userID` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(50) NOT NULL,
  `createdAt` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`userID`, `username`, `password`, `role`, `createdAt`) VALUES
(1000, 'ahmad_z', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1001, 'nurul_h', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1002, 'rajesh_k', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1003, 'lee_mh', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1004, 'sarah_t', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1005, 'aisyah_r', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1006, 'john_l', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1007, 'farah_a', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1008, 'khalid_m', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1009, 'mei_l', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1010, 'ravi_s', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1011, 'siti_n', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1012, 'tan_w', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1013, 'zulfiqar_h', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1014, 'admin_ali', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Administrator', '2025-04-04'),
(1015, 'admin_tan', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Administrator', '2025-04-04'),
(1016, 'admin_kavitha', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Administrator', '2025-04-04'),
(1017, 'admin_raj', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Administrator', '2025-04-04'),
(1018, 'admin_lee', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Administrator', '2025-04-04'),
(1024, 'najmi_n', '04f8996da763b7a969b1028ee3007569eaf3a635486ddab211d512c85b9df8fb', 'Client', '2025-04-04'),
(1026, 'najmi_hazre', 'df447377288e15b0ac44e228eefe48f63aa6db1c416fb5adbcb442b1bdb3c735', 'Client', NULL),
(1027, 'mazrini', '47a48456f63beee010c0523efc6a40ca0b7fbbceb31cbbfbf7c068fcef4aaeaa', 'Client', NULL),
(1028, 'admin_najmi', 'df447377288e15b0ac44e228eefe48f63aa6db1c416fb5adbcb442b1bdb3c735', 'Administrator', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `vehiclemaintenance`
--

CREATE TABLE `vehiclemaintenance` (
  `maintenanceID` int(11) NOT NULL,
  `vehicleID` int(11) NOT NULL,
  `maintenanceDate` date NOT NULL,
  `maintenanceDescription` varchar(255) DEFAULT NULL,
  `maintenanceCost` decimal(10,2) DEFAULT NULL,
  `maintenanceStatus` varchar(50) DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `vehiclemaintenance`
--

INSERT INTO `vehiclemaintenance` (`maintenanceID`, `vehicleID`, `maintenanceDate`, `maintenanceDescription`, `maintenanceCost`, `maintenanceStatus`, `createdBy`) VALUES
(1, 1, '2025-02-15', 'Regular service and oil change', 250.00, 'Completed', NULL),
(2, 2, '2025-02-20', 'Brake pad replacement', 350.00, 'Completed', NULL),
(3, 3, '2025-03-05', 'Air filter replacement and AC service', 300.00, 'Completed', NULL),
(4, 4, '2025-03-10', 'Tire rotation and alignment', 200.00, 'Completed', NULL),
(5, 5, '2025-03-25', 'Engine diagnostics and tuning', 450.00, 'Completed', NULL),
(6, 6, '2025-04-15', '50,000 km major service', 800.00, 'Pending', NULL),
(7, 7, '2025-04-20', 'Windshield replacement due to crack', 1200.00, 'Pending', NULL),
(8, 8, '2025-05-05', 'Scheduled maintenance', 300.00, 'Pending', NULL),
(9, 9, '2025-04-01', 'Dent repair from minor accident', 500.00, 'Completed', NULL),
(10, 10, '2025-04-10', 'Battery replacement', 350.00, 'Completed', NULL),
(11, 11, '2025-02-20', 'Regular service and oil change', 250.00, 'Completed', NULL),
(12, 12, '2025-02-25', 'Brake pad replacement', 350.00, 'Completed', NULL),
(13, 13, '2025-03-10', 'Air filter replacement and AC service', 300.00, 'Completed', NULL),
(14, 14, '2025-03-15', 'Tire rotation and alignment', 200.00, 'Completed', NULL),
(15, 15, '2025-03-30', 'Engine diagnostics and tuning', 450.00, 'Completed', NULL),
(16, 16, '2025-04-20', '50,000 km major service', 800.00, 'Pending', NULL),
(17, 17, '2025-04-25', 'Windshield replacement due to crack', 1200.00, 'Pending', NULL),
(18, 18, '2025-05-10', 'Scheduled maintenance', 300.00, 'Completed', NULL),
(19, 19, '2025-04-05', 'Dent repair from minor accident', 500.00, 'Completed', NULL),
(20, 20, '2025-04-15', 'Battery replacement', 350.00, 'Completed', NULL),
(22, 1, '2025-06-07', 'Windshield repair', 360.00, 'Completed', NULL),
(25, 14, '2025-06-16', 'Side mirror replacement', 45.00, 'Pending', 3000);

-- --------------------------------------------------------

--
-- Table structure for table `vehicles`
--

CREATE TABLE `vehicles` (
  `vehicleID` int(11) NOT NULL,
  `model` varchar(100) DEFAULT NULL,
  `brand` varchar(100) DEFAULT NULL,
  `manufacturingYear` int(11) DEFAULT NULL,
  `availability` tinyint(1) DEFAULT NULL,
  `category` varchar(100) DEFAULT NULL,
  `fuelType` varchar(255) DEFAULT NULL,
  `transmissionType` varchar(255) DEFAULT NULL,
  `mileage` int(11) DEFAULT NULL,
  `ratePerDay` decimal(10,2) DEFAULT NULL,
  `registrationNo` varchar(100) DEFAULT NULL,
  `vehicleImagePath` varchar(255) DEFAULT NULL,
  `isDeleted` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `vehicles`
--

INSERT INTO `vehicles` (`vehicleID`, `model`, `brand`, `manufacturingYear`, `availability`, `category`, `fuelType`, `transmissionType`, `mileage`, `ratePerDay`, `registrationNo`, `vehicleImagePath`, `isDeleted`) VALUES
(1, 'Myvi', 'Perodua', 2021, 1, 'Hatchback', 'Electric', NULL, 15000, 120.00, 'WUX 5815', 'images/vehicles/1749952575024_772.jpeg', 0),
(2, 'Saga', 'Proton', 2021, 1, 'Sedan', 'Petrol', 'Automatic', 25000, 110.00, 'VGD 3329', 'images/vehicles/car.jpg', 0),
(3, 'X70', 'Proton', 2023, 1, 'SUV', 'Petrol', 'Automatic', 8000, 250.00, 'WYB 7421', 'images/vehicles/car.jpg', 0),
(4, 'Alza', 'Perodua', 2020, 1, 'Van', 'Petrol', 'Automatic', 35000, 150.00, 'VEP 6538', 'images/vehicles/car.jpg', 0),
(5, 'Hilux', 'Toyota', 2021, 1, 'Truck', 'Diesel', 'Automatic', 30000, 200.00, 'WVS 1247', 'images/vehicles/car.jpg', 0),
(6, 'City', 'Honda', 2022, 1, 'Sedan', 'Petrol', 'Automatic', 20000, 180.00, 'WBF 9035', 'images/vehicles/car.jpg', 0),
(7, 'HR-V', 'Honda', 2023, 1, 'SUV', 'Petrol', 'Automatic', 10000, 230.00, 'WRF 6210', 'images/vehicles/car.jpg', 0),
(8, 'Axia', 'Perodua', 2021, 1, 'Hatchback', 'Petrol', 'Manual', 28000, 100.00, 'VVT 8712', 'images/vehicles/car.jpg', 0),
(9, 'Persona', 'Proton', 2022, 1, 'Sedan', 'Petrol', 'Automatic', 22000, 130.00, 'WUD 3345', 'images/vehicles/car.jpg', 0),
(10, 'Innova', 'Toyota', 2020, 1, 'Van', 'Petrol', 'Automatic', 40000, 190.00, 'VEG 5674', 'images/vehicles/car.jpg', 0),
(11, 'Aruz', 'Perodua', 2023, 1, 'SUV', 'Petrol', 'Automatic', 5000, 220.00, 'WYX 1234', 'images/vehicles/car.jpg', 0),
(12, 'Bezza', 'Perodua', 2022, 1, 'Sedan', 'Petrol', 'Automatic', 18000, 130.00, 'VGD 5678', 'images/vehicles/car.jpg', 0),
(13, 'Vios', 'Toyota', 2021, 1, 'Sedan', 'Petrol', 'Automatic', 25000, 160.00, 'WYB 9012', 'images/vehicles/car.jpg', 0),
(14, 'Fortuner', 'Toyota', 2020, 0, 'SUV', 'Petrol', 'Automatic', 35000, 280.00, 'VEP 3456', 'images/vehicles/car.jpg', 0),
(15, 'Ranger', 'Ford', 2022, 1, 'Truck', 'Diesel', 'Automatic', 20000, 240.00, 'WVS 7890', 'images/vehicles/car.jpg', 0),
(16, 'Accord', 'Honda', 2023, 1, 'Sedan', 'Petrol', 'Automatic', 10000, 200.00, 'WBF 2345', 'images/vehicles/car.jpg', 0),
(17, 'CR-V', 'Honda', 2021, 0, 'SUV', 'Petrol', 'Automatic', 30000, 250.00, 'WRF 6789', 'images/vehicles/car.jpg', 0),
(18, 'Nissan Navara', 'Nissan', 2022, 1, 'Truck', 'Diesel', 'Automatic', 15000, 230.00, 'VVT 0123', 'images/vehicles/car.jpg', 0),
(19, 'Mazda CX-5', 'Mazda', 2023, 0, 'SUV', 'Petrol', 'Automatic', 8000, 260.00, 'WUD 4567', 'images/vehicles/car.jpg', 0),
(20, 'Kia Sorento', 'Kia', 2020, 1, 'SUV', 'Petrol', 'Automatic', 40000, 240.00, 'VEG 8901', 'images/vehicles/1749955002288_172.webp', 0),
(24, 'X70', 'Proton', 2022, 1, 'Hatchback', 'Petrol', 'Automatic', 12450, 175.00, 'TBU 9245', 'images/vehicles/1750060873958_304.webp', 0);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `administrator`
--
ALTER TABLE `administrator`
  ADD PRIMARY KEY (`adminID`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `phoneNumber` (`phoneNumber`),
  ADD KEY `userID` (`userID`);

--
-- Indexes for table `booking`
--
ALTER TABLE `booking`
  ADD PRIMARY KEY (`bookingID`),
  ADD KEY `createdBy` (`createdBy`),
  ADD KEY `clientID` (`clientID`);

--
-- Indexes for table `bookingvehicle`
--
ALTER TABLE `bookingvehicle`
  ADD PRIMARY KEY (`bookingID`,`vehicleID`),
  ADD KEY `vehicleID` (`vehicleID`);

--
-- Indexes for table `client`
--
ALTER TABLE `client`
  ADD PRIMARY KEY (`clientID`),
  ADD UNIQUE KEY `phoneNumber` (`phoneNumber`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `userID` (`userID`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`paymentID`),
  ADD KEY `bookingID` (`bookingID`),
  ADD KEY `payment_admin_handledby` (`handledBy`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`userID`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `vehiclemaintenance`
--
ALTER TABLE `vehiclemaintenance`
  ADD PRIMARY KEY (`maintenanceID`),
  ADD KEY `vehicleID` (`vehicleID`),
  ADD KEY `createdBy` (`createdBy`);

--
-- Indexes for table `vehicles`
--
ALTER TABLE `vehicles`
  ADD PRIMARY KEY (`vehicleID`),
  ADD UNIQUE KEY `registrationNo` (`registrationNo`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `administrator`
--
ALTER TABLE `administrator`
  MODIFY `adminID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3006;

--
-- AUTO_INCREMENT for table `booking`
--
ALTER TABLE `booking`
  MODIFY `bookingID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `client`
--
ALTER TABLE `client`
  MODIFY `clientID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2023;

--
-- AUTO_INCREMENT for table `payment`
--
ALTER TABLE `payment`
  MODIFY `paymentID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `userID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1029;

--
-- AUTO_INCREMENT for table `vehiclemaintenance`
--
ALTER TABLE `vehiclemaintenance`
  MODIFY `maintenanceID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `vehicles`
--
ALTER TABLE `vehicles`
  MODIFY `vehicleID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `administrator`
--
ALTER TABLE `administrator`
  ADD CONSTRAINT `administrator_ibfk_1` FOREIGN KEY (`userID`) REFERENCES `user` (`userID`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `booking`
--
ALTER TABLE `booking`
  ADD CONSTRAINT `booking_ibfk_1` FOREIGN KEY (`createdBy`) REFERENCES `administrator` (`adminID`),
  ADD CONSTRAINT `booking_ibfk_2` FOREIGN KEY (`clientID`) REFERENCES `client` (`clientID`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `bookingvehicle`
--
ALTER TABLE `bookingvehicle`
  ADD CONSTRAINT `bookingvehicle_ibfk_1` FOREIGN KEY (`bookingID`) REFERENCES `booking` (`bookingID`),
  ADD CONSTRAINT `bookingvehicle_ibfk_2` FOREIGN KEY (`vehicleID`) REFERENCES `vehicles` (`vehicleID`);

--
-- Constraints for table `client`
--
ALTER TABLE `client`
  ADD CONSTRAINT `client_ibfk_1` FOREIGN KEY (`userID`) REFERENCES `user` (`userID`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `payment_admin_handledby` FOREIGN KEY (`handledBy`) REFERENCES `administrator` (`adminID`),
  ADD CONSTRAINT `payment_ibfk_1` FOREIGN KEY (`bookingID`) REFERENCES `booking` (`bookingID`);

--
-- Constraints for table `vehiclemaintenance`
--
ALTER TABLE `vehiclemaintenance`
  ADD CONSTRAINT `vehiclemaintenance_ibfk_1` FOREIGN KEY (`createdBy`) REFERENCES `administrator` (`adminID`),
  ADD CONSTRAINT `vehiclemaintenance_ibfk_2` FOREIGN KEY (`vehicleID`) REFERENCES `vehicles` (`vehicleID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
