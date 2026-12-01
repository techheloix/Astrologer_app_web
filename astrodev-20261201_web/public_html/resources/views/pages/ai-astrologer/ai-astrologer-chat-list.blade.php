@extends('frontend.layout.master')
<meta name="csrf-token" content="{{ csrf_token() }}">

@php
use Symfony\Component\HttpFoundation\Session\Session;
$session = new Session();
$token = $session->get('token');
@endphp
<style>
    /* Dark mode: app.min.css forces a white background on .expert-search-section on mobile, hiding the light heading */
    body.home-dark-mode .expert-search-section,
    body.home-dark-mode .expert-search-section #expert-search,
    body.home-dark-mode .expert-search-section .expert-search-form,
    body.home-dark-mode .chat-list-title-bar,
    body.home-dark-mode .chat-list-title-bar.bg-white { background: transparent !important; background-color: transparent !important; }
    body.home-dark-mode .expert-search-section { border-color: rgba(255,255,255,.08) !important; }
    body.home-dark-mode .expert-search-section .round { border-color: rgba(251,191,36,.35) !important; border-radius: 12px; }
    body.home-dark-mode .chat-list-title-bar h1 { color: #f8fafc !important; }
    .chat-list-title-bar h1 { margin: 0; padding: 10px 4px; }

    /* Dark mode: Intake Form popup */
    body.home-dark-mode #intake .modal-content { background: #181512 !important; border: 1px solid rgba(251,191,36,.25) !important; border-radius: 14px; box-shadow: 0 20px 50px rgba(0,0,0,.7); }
    body.home-dark-mode #intake .modal-header { border-bottom: 1px solid rgba(255,255,255,.08) !important; }
    body.home-dark-mode #intake .modal-title { color: #f8fafc !important; }
    body.home-dark-mode #intake .modal-body, body.home-dark-mode #intake .modal-body .bg-white { background: transparent !important; }
    body.home-dark-mode #intake label:not(.btn) { color: #e2e8f0 !important; }
    body.home-dark-mode #intake .color-red { color: #f87171 !important; }
    body.home-dark-mode #intake label.btn-info {
        background: rgba(251,191,36,.08) !important; border: 1px solid rgba(251,191,36,.5) !important;
        color: #fbbf24 !important; border-radius: 20px; padding: 5px 14px; margin: 0 4px 8px 0; font-weight: 600; box-shadow: none !important;
    }
    body.home-dark-mode #intake label.btn-info:hover { background: rgba(251,191,36,.2) !important; }
    body.home-dark-mode #intake label.btn-info.active,
    body.home-dark-mode #intake label.btn-info:has(input:checked) { background: #fbbf24 !important; border-color: #fbbf24 !important; color: #111 !important; }
    body.home-dark-mode #intake .btn-chat { background: #fbbf24 !important; color: #111 !important; border: 0 !important; font-weight: 700; border-radius: 10px; }
    body.home-dark-mode #intake .btn-chat span { color: #111 !important; }
    body.home-dark-mode #intake h5 { color: #fbbf24 !important; }
    body.home-dark-mode .modal-backdrop.show { opacity: .75; }

    /* Dark mode: astrologer cards — skills / languages / price / FREE were rendering dim grey */
    body.home-dark-mode #expert-list .psychic-card {
        background: linear-gradient(180deg, rgba(255,255,255,.05) 0%, rgba(255,255,255,.02) 100%) !important;
        border: 1px solid rgba(251,191,36,.22) !important;
    }
    body.home-dark-mode #expert-list .psychic-card ul li.w-100 a.colorblack { color: #f8fafc !important; }
    body.home-dark-mode #expert-list .psychic-card ul li.w-100 span.color-red { color: #fbbf24 !important; opacity: 1 !important; }
    body.home-dark-mode #expert-list .psychic-card ul li.w-100 span.exp-language,
    body.home-dark-mode #expert-list .psychic-card ul li.w-100 span.font-12.d-block:not(.color-red) { color: #e2e8f0 !important; opacity: 1 !important; }
    body.home-dark-mode #expert-list .psychic-card .exprt-price,
    body.home-dark-mode #expert-list .psychic-card .exprt-price del { color: #f8fafc !important; opacity: 1 !important; }
    body.home-dark-mode #expert-list .psychic-card .free-badge { color: #4ade80 !important; font-weight: 700; opacity: 1 !important; }
    body.home-dark-mode #expert-list .psychic-card .psy-review-section .colorblack { color: #e2e8f0 !important; }
    body.home-dark-mode #expert-list .psychic-card .psy-review-section .color-brown { color: #fbbf24 !important; }
    body.home-dark-mode #expert-list .psychic-card .status-badge-txt { color: #14532d !important; }
    #loader {
        position: fixed;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        z-index: 9999; /* Ensure it's on top of other content */
    }

    .sf_chat_button {
        display: none;
    }
    .sf_chat_button1 {
        position: fixed;
        bottom: 12px;
        right: 12px;
        z-index: 99;
        font-family: Gilroy, Inter, sans-serif;
    }
    .sf_chat_button1 button {
        border-radius: 50%;
        padding: 0;
        border: none;
        background: none;
    }
    .sf_chat_button1 svg {
        display: inline-block;
    }
</style>
@section('content')

{{-- The floating "Chat with master Astrologer" quick-icon that used to live
     here bypassed this entire selection page (straight to a single bot, with
     its own separate — and separately buggy — pricing-consent popup). The
     customer is already on the AI Astrologer picker; the per-card "Chat"
     buttons below are the only entry point now, each going through its own
     profile check and the pricing consent added to the intake-form flow. --}}

<div class="pt-1 pb-1 bg-red d-none d-md-block AstroDev Guru-breadcrumb">
    <div class="container">
        <div class="row afterLoginDisplay">
            <div class="col-md-12 d-flex align-items-center">
                <span style="text-transform: capitalize; ">
                    <span class="text-white breadcrumbs">
                        <a href="{{ route('front.home') }}" style="color:white;text-decoration:none">
                            <i class="fa fa-home font-18"></i>
                        </a>
                        <i class="fa fa-chevron-right"></i> <span class="breadcrumbtext">Chat With AstroDev</span>
                    </span>
                </span>
            </div>
        </div>
    </div>
</div>


<div class="py-md-3 expert-search-section">
    <div class="container">
        <div class="row">
            <div class="col-lg-12" id="experts" style="overflow:hidden;">
                <div id="expert-search" class="my-3 my-md-0">
                    <div class="expert-search-form">
                        <div class="row mx-auto px-2 px-md-0 flex-md-nowrap align-items-center round">
                            <div  class="col-12 col-md-3 col-sm-auto text-left d-flex justify-content-between align-items-center w-100 bg-white px-0 chat-list-title-bar">
                                <h1 class="font-22 font-weight-bold">Chat With AstroDev</h1>
                            </div>
                            {{-- <div class="d-flex align-items-center justify-content-end w-100">
                                <a class="btn btn-chat shadow-md mr-2 mt-10 d-inline checkBalance" id="checkBalance">
                                    <img src="http://localhost/astroway-pro-backend/public/frontend/astrowaycdn/dashaspeaks/web/content/astroway/images/ai.png" width="20" height="20" alt="">
                                    Master AI Astro Chat
                                </a>
                            </div> --}}

                            {{-- <div class="col-ms-12 col-md-3 d-none d-md-block" id="searchExpert">
                                <form action="{{ route('front.chatList') }}" method="GET">
                                    <div class="search-box">
                                        <input value="{{ isset($searchTerm) ? $searchTerm : '' }}"
                                        class="form-control rounded" name="s" placeholder="Search AI Astrologer"
                                        type="search" autocomplete="off">
                                        <button type="submit" class="btn btn-link search-btn" id="search-button">
                                            <i class="fa fa-search"></i>
                                        </button>
                                    </div>
                                </form>
                            </div> --}}
                            {{-- <div class="col-ms-12 col-md-3 d-none d-md-flex nowrap align-items-center pl-md-0 pt-2 pb-2 " id="sortExpert">
                                <select class="form-control font13 rounded" name="sortBy" onchange="onSortExpertList()" id="psychicOrderBy">
                                    <option value="1" {{ $sortBy == '1' ? 'selected' : '' }}>Online</option>
                                    <option value="experienceLowToHigh" {{ $sortBy == 'experienceLowToHigh' ? 'selected' : '' }}>Low Experience</option>
                                    <option value="experienceHighToLow" {{ $sortBy == 'experienceHighToLow' ? 'selected' : '' }}>High Experience</option>
                                    <option value="priceLowToHigh" {{ $sortBy == 'priceLowToHigh' ? 'selected' : '' }}> Lowest Price</option>
                                    <option value="priceHighToLow" {{ $sortBy == 'priceHighToLow' ? 'selected' : '' }}> Highest Price</option>
                                </select>
                            </div> --}}
                            {{-- <div class="col-ms-12 col-md-3 d-none d-md-flex nowrap align-items-center pl-md-0 pt-2 pb-2" id="filterExpertCategory">
                                <select name="astrologerCategoryId" onchange="onFilterExpertCategoryList()" class="form-control font13 rounded" id="psychicCategories">
                                    <option value="0" {{ $astrologerCategoryId == '0' ? 'selected' : '' }}>All</option>
                                    @foreach ($getAstrologerCategory['recordList'] as $category)
                                    <option value="{{ $category['id'] }}"
                                    {{ $astrologerCategoryId == $category['id'] ? 'selected' : '' }}>
                                    {{ $category['name'] }} </option>
                                    @endforeach
                                </select>
                            </div> --}}
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>



<div class="container">
    <div class="row">

        <div class="col-sm-12 expert-search-section-height">
            <div id="expert-list" class="py-4 ">

                @foreach ($aiAstrologers as $astro)
                <div id="ATAAIOfferTile" class="psychic-card overflow-hidden expertOnline ask-guruji" data-astro-id="{{ @$astro->id }}">
                    <span class=" must-try-badge font-10 position-absolute font-weight-semi text-center align-items-center justify-content-center text-white">Must Try</span>
                    <ul class="list-unstyled d-flex mb-0">
                        <li class="mr-3 position-relative psychic-presence status-online" data-status="online">
                            <a href="javascript:void(0);">
                                <div class="psyich-img position-relative">
                                    @if ($astro->image)
                                    <img src="{{ asset($astro->image) }}"width="80" height="80"
                                    style="border-radius:50%;" loading="lazy">
                                    @else
                                    <img src="{{ asset('public/frontend/astrowaycdn/dashaspeaks/web/content/images/user-img-new.png') }}"
                                    width="80" height="80" style="border-radius:50%;">
                                    @endif
                                </div>
                            </a>
                            <div class="status-badge specific-Clr-Busy" title="Online"></div>
                            <div class="status-badge specific-Clr-Online" title="Online"></div>
                            <div class="status-badge-txt text-center specific-Clr-Online">
                                <span id=""title="Online" class="status-badge-txt specific-Clr-Online tooltipex">Online</span>
                            </div>
                        </li>

                        <li class="w-100 overflow-hidden">
                            <a href="" class="colorblack font-weight-semi font16 mt-0 ml-0 mr-0 mb-0 p-0 text-capitalize d-block"
                            data-toggle="tooltip" title="">{{ $astro->name }}</a><span
                            class="font-12 d-block color-red">{{ implode(',', $astro->all_skills_names->toArray()) }}</span>
                            <span class="font-12 d-block exp-language">{{ $astro->languages_names->isNotEmpty() ? implode(', ', $astro->languages_names->toArray()) : 'Hindi, English' }}</span>
                            <span class="font-12 d-block"> Exp :{{ $astro->experience }} Years</span>

                            @if ($isFreeAvailable == 1)
                            <span class="font-12 font-weight-semi-bold d-flex">
                                <span class="exprt-price">
                                    <del>{{ $currency['value'] }}{{ $astro->chat_charge }}</del>
                                    /Min
                                </span>
                                <span class="free-badge text-uppercase color-red ml-2">Free</span>
                            </span>
                            @else
                            <span class="font-12 font-weight-semi-bold d-flex">
                                <span class="exprt-price">
                                    {{ $currency['value'] }}{{ $astro->chat_charge }}
                                    /Min
                                </span>
                            </span>
                            @endif
                        </li>
                    </ul>


                    <div class="d-flex align-items-end position-relative">
                        <div class="d-block">
                            <div class="row">
                                <div class="psy-review-section col-6">
                                    <a href="javascript:void(0);">
                                        <span class="colorblack font-12 m-0 p-0 d-block">
                                            Category:

                                            <span class="font-12 font-weight-bold m-0 p-0 color-brown">
                                                {{ @$astro->about }}
                                                {{-- {{  implode(',', $astro->categories_names->toArray()) }} --}}
                                            </span>
                                        </span>
                                    </a>
                                </div>
                                <div class="col-3 ml-5">
                                    <a class="btn-block btn btn-call  align-items-center " role="button" data-toggle="modal"
                                    @if (authcheck()) data-target="#intake" @else data-target="#loginSignUp" @endif>
                                    <i class="fa-regular fa-comment"></i> </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                @endforeach
            </div>
        </div>
    </div>
</div>
{{-- $isProfileComplete comes from the controller now — it checks birthDate, birthTime,
     birthPlace AND the intakeform lat/lon/timezone, matching exactly what the AI
     Astrologer pipeline itself requires, so an incomplete profile is caught here
     instead of surfacing confusingly mid-chat. --}}

{{-- Intake Form --}}
<div class="modal fade rounded mt-2 mt-md-5 " id="intake" tabindex="-1" role="dialog" aria-labelledby="myLargeModalLabel" aria-hidden="true" data-backdrop="static" data-keyboard="false">
    <div class="modal-dialog modal-md modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h4 class="modal-title font-weight-bold">
                    Intake Form
                </h4>
                <button type="button" class="close" data-dismiss="modal">&times;</button>
            </div>
            <div class="modal-body pt-0 pb-0">
                <div class="bg-white body">
                    <div class="row ">
                        <div class="col-lg-12 col-12 ">
                            <div class="mb-3 ">
                                <form class="px-3 font-14" method="post" id="intakeForm">
                                    @csrf
                                    @if (authcheck())
                                    <input type="hidden" name="userId" value="{{ authcheck()['id'] }}">
                                    @endif
                                    <input type="hidden" name="astrologerId" id="astroId" value="">
                                    <input type="hidden" name="charge" id="astroCharge" value="">
                                    <div class="row">

                                        @if (authcheck())
                                        @if ($isFreeAvailable == false)
                                        <input type="hidden" name="isFreeSession" value="0">
                                        <div class="col-12 py-3">
                                            <div class="form-group mb-0">
                                                <label>Select Time You want to chat<span
                                                    class="color-red">*</span>
                                                </label><br>
                                                <div class="btn-group-toggle" data-toggle="buttons">
                                                    <label class="btn btn-info btn-sm">
                                                        <input type="radio" name="chat_duration"
                                                        id="chat_duration600" required value="600"> 10 mins
                                                    </label>
                                                    <label class="btn btn-info btn-sm">
                                                        <input type="radio" name="chat_duration"
                                                        id="chat_duration1200" required value="1200"> 20 mins
                                                    </label>
                                                    <label class="btn btn-info btn-sm">
                                                        <input type="radio" name="chat_duration"
                                                        id="chat_duration1800" required value="1800"> 30 mins
                                                    </label>
                                                </div>
                                            </div>
                                        </div>
                                        @else
                                        <input type="hidden" name="chat_duration" value="300">
                                        <h5 class="text-center pl-5 pt-2">Your free chat is available!</h5>
                                        @endif
                                        @endif

                                    </div>

                                    <div class="col-12 col-md-12 py-3">
                                        <div class="row">
                                            <div class="col-12 pt-md-3 text-center mt-2">
                                                <button class="font-weight-bold ml-0 w-100 btn btn-chat"  id="loaderintakeBtn" type="button" style="display:none;"  disabled>
                                                    <span class="spinner-border spinner-border-sm" role="status"
                                                    aria-hidden="true"></span> Loading...
                                                </button>
                                                <button type="submit" class="btn btn-block btn-chat px-4 px-md-5 mb-2" id="intakeBtn">Start Chat
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div id="loader" style="display: none;" class="text-center">
        <div class="spinner-border" role="status">
            <span class="sr-only">Loading...</span>
        </div>
    </div>
    
   

</div>



{{-- End Intake form --}}

@endsection


@section('scripts')

<script>
    $('.btn-call').on('click', function() {
        var astrologerCard = $(this).closest('.psychic-card');
        var astrologerId = astrologerCard.data('astro-id');
        var astroChargeText = astrologerCard.find('.exprt-price').text().trim();

        // Extract numerical value from the charge text
        var astroCharge = parseFloat(astroChargeText.match(/[\d.]+/));

        // Set values to hidden fields
        $('#astroId').val(astrologerId);
        $('#astroCharge').val(astroCharge);

    });


</script>

<script>
    $.ajaxSetup({
        headers: {
            'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
        }
    });
    $(document).ready(function() {
        $('#intakeBtn').click(function(e) {
            e.preventDefault();

            var form = document.getElementById('intakeForm');
            if (form.checkValidity() === false) {
                form.reportValidity();
                return;
            }
            

            

            $('#intakeBtn').hide();
            $('#loaderintakeBtn').show();
            setTimeout(function() {
                $('#intakeBtn').show();
                $('#loaderintakeBtn').hide();
            }, 500);

            var astrocharge = $("#astroCharge").val();
            var formData = $('#intakeForm').serialize();

            // Parse form data as URL parameters
            var urlParams = new URLSearchParams(formData);
            var chat_duration = parseInt(urlParams.get('chat_duration'));
            var chat_duration_minutes = Math.ceil(chat_duration / 60);
            var total_charge = astrocharge * chat_duration_minutes;
            var isFreeAvailable = "{{ $isFreeAvailable }}";
            var freeChatConsent = @json((bool) $isFreeAvailable);
            var wallet_amount = "{{ $wallet_amount }}";

                        // Check profile completion from the Blade variable
            var isProfileComplete = @json($isProfileComplete);

            if (!isProfileComplete) {
                // Profile incomplete, show SweetAlert
                Swal.fire({
                    title: 'Profile Incomplete',
                    text: 'Your profile is incomplete. Please provide your Date of Birth, Birth Time and Place of Birth.',
                    icon: 'warning',
                    confirmButtonText: 'Update Profile',
                    showCancelButton: true,
                    cancelButtonText: 'Cancel'
                }).then((result) => {
                    if (result.isConfirmed) {
                        // Redirect to profile update page
                        window.location.href = '/my-account?return=' + encodeURIComponent(window.location.pathname + window.location.search); // Adjust to your profile update route
                    }
                });
           
            }else{

            // Show the pricing consent before actually starting a paid chat —
            // this used to jump straight into the AJAX call with no confirmation.
            Swal.fire({
                icon: 'question',
                title: 'Start this chat?',
                html: freeChatConsent ? 'Your first chat is <strong>FREE</strong> (up to 5 minutes). No amount will be charged. Do you want to continue?' : 'This AI Astrologer chat costs <strong>' + "{{ $currency['value'] ?? '₹' }}" + astrocharge + '</strong> per minute (about <strong>' + "{{ $currency['value'] ?? '₹' }}" + total_charge + '</strong> for ' + chat_duration_minutes + ' min). Do you want to continue?',
                showCancelButton: true,
                confirmButtonText: 'Continue',
                cancelButtonText: 'Cancel'
            }).then((consent) => {
                if (!consent.isConfirmed) {
                    return;
                }

            $.ajax({
                url: "{{ route('ai.chat.page') }}",
                type: 'POST',
                data: formData,
                success: function(response) {
                    if (response.warning) {
                        var lowBalance = response.needAmount !== undefined;
                        Swal.fire({
                            icon: 'warning',
                            title: lowBalance ? 'Add money to your wallet' : 'Warning',
                            text: lowBalance
                                ? 'This chat needs ' + "{{ $currency['value'] ?? '₹' }}" + response.needAmount + ' but your wallet has ' + "{{ $currency['value'] ?? '₹' }}" + Number(response.userBalance).toFixed(2) + '. Please add money to your wallet to start the chat.'
                                : response.warning,
                            showCancelButton: lowBalance,
                            confirmButtonText: lowBalance ? 'Add Money' : 'OK',
                            cancelButtonText: 'Cancel'
                        }).then(function(r) {
                            if (lowBalance && r.isConfirmed) {
                                window.location.href = "{{ route('front.walletRecharge') }}";
                            }
                        });
                        $('#intakeBtn').show();
                        $('#loaderintakeBtn').hide();
                    } else if (response.success) {
                        $('#intakeBtn').hide();
                        $('#loaderintakeBtn').show();

                        // The paid session is created server-side; the server (not this page)
                        // decides price, duration and end time. If an earlier conversation with
                        // this astrologer exists, ask whether to continue it or start fresh.
                        function startSession(mode) {
                            $.ajax({
                                url: "{{ route('ai.chat.session.start') }}",
                                type: 'POST',
                                data: {
                                    astrologer_id: response.astrologerId,
                                    chat_duration: response.chat_duration,
                                    mode: mode
                                },
                                success: function(res) {
                                    if (res.redirect) {
                                        location.href = res.redirect;
                                    } else {
                                        Swal.fire({ icon: 'warning', title: 'Warning', text: res.warning || 'Could not start the chat.' });
                                        $('#intakeBtn').show();
                                        $('#loaderintakeBtn').hide();
                                    }
                                },
                                error: function(xhr) {
                                    toastr.error('Could not start the chat. Please try again.');
                                    $('#intakeBtn').show();
                                    $('#loaderintakeBtn').hide();
                                }
                            });
                        }

                        if (response.hasPrevious) {
                            Swal.fire({
                                icon: 'question',
                                title: 'Continue your previous conversation?',
                                text: 'You already have a conversation with this astrologer. Would you like to continue from where you left off or start a new chat?',
                                showCancelButton: true,
                                showDenyButton: true,
                                confirmButtonText: 'Continue Previous Chat',
                                denyButtonText: 'Start New Chat',
                                cancelButtonText: 'Cancel',
                                allowOutsideClick: false
                            }).then(function(choice) {
                                if (choice.isConfirmed) {
                                    startSession('continue');
                                } else if (choice.isDenied) {
                                    startSession('new');
                                } else {
                                    $('#intakeBtn').show();
                                    $('#loaderintakeBtn').hide();
                                }
                            });
                        } else {
                            startSession(null);
                        }
                        // location.href = "{{ route('ai.chatting.page') }}?userId=" + response.userId + "&astrologerId=" + response.astrologerId + "&charge=" + response.charge + "&chat_duration=" + response.chat_duration + "&userName=" + response.userName;
                    }
                },
                error: function(xhr, status, error) {
                    toastr.error(xhr.responseText);
                }
            });
            });
            }
        });

    });
</script>

@endsection
