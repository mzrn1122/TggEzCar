<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <jsp:include page="client-header.jsp" />
    </head>
    <body>
        <!-- Hero Section Start -->
        <div class="container-fluid p-0 mb-5">
            <div id="header-carousel" class="carousel slide" data-bs-ride="carousel">
                <div class="carousel-inner">
                    <div class="carousel-item active">
                        <img class="w-100" src="img/carousel-bg-1.jpg" alt="Car Rental Service">
                        <div class="carousel-caption d-flex align-items-center">
                            <div class="container">
                                <div class="row align-items-center justify-content-center justify-content-lg-start">
                                    <div class="col-10 col-lg-7 text-center text-lg-start">
                                        <h6 class="text-white text-uppercase mb-3 animated slideInDown">// Welcome to TggEzCar Rental //</h6>
                                        <h1 class="display-3 text-white mb-4 pb-3 animated slideInDown">Your Trusted Car Rental Service</h1>
                                        <a href="available-vehicles.jsp" class="btn btn-primary py-3 px-5 animated slideInDown">View Vehicles</a>
                                    </div>
                                    <div class="col-lg-5 d-none d-lg-flex animated zoomIn">
                                        <img class="img-fluid" src="img/carousel-1.png" alt="Car Rental">
                                    </div>
                                </div>   
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- Hero Section End -->

        <!-- Service Section Start -->
        <div class="container-xxl service py-5">
            <div class="container">
                <div class="text-center wow fadeInUp" data-wow-delay="0.1s">
                    <h6 class="text-primary text-uppercase">// Our Service //</h6>
                    <h1 class="mb-5">Explore Our Service</h1>
                </div>
                <div class="row g-4">
                    <div class="col-lg-4">
                        <div class="service-item rounded h-100 p-5">
                            <div class="d-flex align-items-center ms-n5 mb-4">
                                <div class="service-icon flex-shrink-0 bg-white rounded-end me-4">
                                    <i class="fa fa-car-side fa-2x text-primary"></i>
                                </div>
                                <h4 class="mb-0">Car Rental</h4>
                            </div>
                            <p class="mb-4">Experience our premium car rental service with a wide selection of vehicles to choose from.</p>
                        </div>
                    </div>
                    <div class="col-lg-8">
                        <div class="row g-4">
                            <div class="col-md-6">
                                <div class="service-item rounded h-100 p-5">
                                    <div class="d-flex align-items-center ms-n5 mb-4">
                                        <div class="service-icon flex-shrink-0 bg-white rounded-end me-4">
                                            <i class="fa fa-tools fa-2x text-primary"></i>
                                        </div>
                                        <h4 class="mb-0">Maintenance</h4>
                                    </div>
                                    <p class="mb-4">Regular maintenance and care for all our vehicles to ensure your safety.</p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="service-item rounded h-100 p-5">
                                    <div class="d-flex align-items-center ms-n5 mb-4">
                                        <div class="service-icon flex-shrink-0 bg-white rounded-end me-4">
                                            <i class="fa fa-headset fa-2x text-primary"></i>
                                        </div>
                                        <h4 class="mb-0">24/7 Support</h4>
                                    </div>
                                    <p class="mb-4">Round-the-clock customer support to assist you with any queries or issues.</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- Service Section End -->

        <!-- Team Section Start -->
        <div class="container-xxl py-5">
            <div class="container">
                <div class="text-center">
                    <h6 class="text-primary text-uppercase">// Our Team //</h6>
                    <h1 class="mb-5">Meet Our Team</h1>
                </div>
                <div class="row g-4">
                    <div class="col-lg-3 col-md-6">
                        <div class="team-item">
                            <div class="position-relative overflow-hidden text-center">
                                <img class="img-fluid" src="img/admin-1.jpg" alt="Naim Najmi" style="max-width: 50%;">
                            </div>
                            <div class="text-center p-4">
                                <h5 class="mb-0">Naim Najmi</h5>
                                <small>Admin</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-3 col-md-6">
                        <div class="team-item">
                            <div class="position-relative overflow-hidden text-center">
                                <img class="img-fluid" src="img/admin-2.jpg" alt="Farah Amalin" style="max-width: 50%;">
                            </div>
                            <div class="text-center p-4">
                                <h5 class="mb-0">Farah Amalin</h5>
                                <small>Admin</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-3 col-md-6">
                        <div class="team-item">
                            <div class="position-relative overflow-hidden text-center">
                                <img class="img-fluid" src="img/admin-3.jpg" alt="Thovesini" style="max-width: 50%;">
                            </div>
                            <div class="text-center p-4">
                                <h5 class="mb-0">Thovesini</h5>
                                <small>Admin</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-3 col-md-6">
                        <div class="team-item">
                            <div class="position-relative overflow-hidden text-center">
                                <img class="img-fluid" src="img/admin-4.jpg" alt="Mazrini" style="max-width: 50%;">
                            </div>
                            <div class="text-center p-4">
                                <h5 class="mb-0">Mazrini</h5>
                                <small>Admin</small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- Team Section End -->

        <jsp:include page="client-footer.jsp" />
    </body>
</html> 