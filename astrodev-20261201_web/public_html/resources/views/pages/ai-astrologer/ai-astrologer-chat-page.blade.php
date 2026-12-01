@extends('frontend.layout.master')
<meta name="csrf-token" content="{{ csrf_token() }}">


<style>
.sf_chat_button {
    display: none !important;
    }
    .chat-box {
        height: 400px;
        overflow-y: auto;
        margin-bottom: 20px;
        padding: 15px;
        border-radius: 10px;
        width: 100%;
    }
    .chat-message {
        margin-bottom: 15px;
        display: flex;
        align-items: flex-end;
    }
    .chat-message.user {
        justify-content: flex-end;
    }
    .chat-message.assistant {
        /* Was display:inline-block, which made consecutive assistant
           bubbles flow side-by-side on the same row instead of stacking —
           invisible before since the old AI-written greeting was always
           one single paragraph; the fixed two-line greeting exposed it. */
        display: flex;
    }
    .chat-message.assistant p {
        margin-top: 0;
        margin-bottom: 0!important;
        /* The site's dark theme gives <p> a light colour, which was
           near-invisible on the light-grey assistant bubble. */
        color: #212529 !important;
    }
    .chat-message p {
        display: inline-block;
        padding: 10px 15px;
        border-radius: 5px;
        /* word-wrap: break-word;  */
    }
    .chat-message.user p {
        background-color: #7ca9ec;
        color: #fff;
        box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
    }
    .chat-message.assistant {
        background-color: #e9ecef;
        color: #333;
        box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
        border-radius:5px;
    }
    @media (max-width: 768px) {
        .chat-container {
            padding: 15px;
        }
    }

    .code-block {
        background-color: #2d2d2d;
        color: #ffffff;
        padding: 15px;
        border-radius: 5px;
        font-family: monospace;
        position: relative;
        margin: auto;
        display: block;
        max-width: 100%;
    }
    .copy-btn {
        position: absolute;
        top: 10px;
        right: 10px;
        background-color: transparent;
        color: #ffffff;
        border: 1px solid #ffffff;
        padding: 5px 10px;
        border-radius: 5px;
        cursor: pointer;
        font-size: 12px;
    }
    .copy-btn:hover {
        background-color: rgba(255, 255, 255, 0.2);
    }
    .bash-label {
        position: absolute;
        top: 10px;
        left: 10px;
        background-color: #2d2d2d;
        color: #ffffff;
        border-radius: 5px;
        padding: 2px 8px;
        font-size: 12px;
    }
    .rounded {
        border: 1px solid #e4e5e6;
        border-radius: 10px !important;
    }
    .attachment-icon {
        cursor: pointer;
    }
    .attachment-icon i {
        padding: 10px;
        color: #aaa;
    }
    .attachment-icon:hover i {
        color: #333;
    }
    .chat-message-right {
        max-width: 70% !important;
    }
    .chat-message-left {
        max-width: 70% !important;
    }
    .chat-message-left {
        display: flex;
        flex-direction: column;
        gap: 15px;
    }
    .message-user-left-img {
        display: flex;
        gap: 10px;
        justify-content: start;
        align-items: center;
    }
    .message-user-left-img img {
        width: 40px;
        height: 40px;
        border-radius: 50%;
        object-fit: cover;
    }
    .message-user-left-text {
        position: relative;
        padding: 15px 25px;
        background-color: #ffffff;
        border-radius: 15px;
        color: #000000;
        max-width: 250px;
    }
    .message-user-left-text::before {
        content: '';
        position: absolute;
        top: -26px;
        left: 15px;
        border-right: 15px solid transparent;
        border-top: 15px solid transparent;
        border-left: 0px solid transparent;
        border-bottom: 15px solid #ffffff;
    }
    .chat-messages.p-4 {
        background : #ececec;
    }
    .chat-message.chat-message-right {
        display: flex;
        flex-direction: column;
        align-items: end;
        gap: 15px;
    }
    .message-user-right {
        display: flex;
        flex-direction: column;
        align-items: end;
        gap: 15px;
    }
    .message-user-right-img {
        display: flex;
        gap: 10px;
        justify-content: end;
        align-items: center;
    }
    .message-user-right-img img {
        width: 40px;
        height: 40px;
        border-radius: 50%;
        object-fit: cover;
    }
    .message-user-right-text {
        position: relative;
        padding: 15px 25px;
        background-color: #c5e2e8;
        border-radius: 15px;
        color: #000000;
        width: 250px;
    }
    .message-user-right-text::before {
        content: '';
        position: absolute;
        top: -26px;
        right: 15px;
        border-right: 0px solid transparent;
        border-top: 15px solid transparent;
        border-left: 15px solid transparent;
        border-bottom: 15px solid #c5e2e8;
    }
    .bg-msg {
        background: #207678c4 !important;
    }
    #test{
        font-size: 18px;
        width: 38px;
        height: 38px;
        border-radius: 50%;
        border: none;
        background-color: #207678;
        color: #ffffff;
        cursor: pointer;
    }
    .btn-new {
        width: 10% !important;
    }
    /* Show the profile details, timer, and controls in mobile view */
    @media (max-width: 767.98px) {
        .chat-messages {
            padding-bottom: 120px;
        }
        .card .py-2 {
            display: block !important;
        }
        #timerContainer {
            display: block !important;
            text-align: center;
        }
        .input-group {
            padding: 10px;
        }
        .rounded-circle {
            width: 30px;
            height: 30px;
        }
        .flex-grow-1 strong {
            font-size: 14px;
        }
        .fa-paperclip, .fa-face-smile {
            font-size: 14px;
        }
        #remainingTime {
            font-size: 14px;
        }
        #endChat {
            font-size: 12px;
            padding: 5px 10px;
        }
        .btn-new {
            font-size: 12px !important;
            width: 42% !important;
        }
    }

    button:disabled, input:disabled, select:disabled, textarea:disabled {
        opacity: 0.5;
        cursor: not-allowed;
    }
</style>

<style>
    .typing-loader{
        margin-top:-20px;
        margin-left:80%;
        width: 6px;
        height: 6px;
        -webkit-animation: line 1s linear infinite alternate;
        -moz-animation: line 1s linear infinite alternate;
        animation: line 1s linear infinite alternate;
    }
    #typing-loader{
        background: #e9ecef!important;
        display:flex;
        font-size: 18px;
    }
    .p{
        padding-right:55px!important;
        margin: 0!important;
        margin-left: -30px!important;
    }

    @-webkit-keyframes line{
        0%{

            background-color: rgba(0,0,0, 1);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,0.2),
            24px 0px 0px 0px rgba(0,0,0,0.2);

        }
        25%{
            background-color: rgba(0,0,0, 0.4);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,2),
            24px 0px 0px 0px rgba(0,0,0,0.2);

        }
        75%{ background-color: rgba(0,0,0, 0.4);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,0.2),
            24px 0px 0px 0px rgba(0,0,0,2);

        }
    }

    @-moz-keyframes line{
        0%{

            background-color: rgba(0,0,0, 1);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,0.2),
            24px 0px 0px 0px rgba(0,0,0,0.2);

        }
        25%{
            background-color: rgba(0,0,0, 0.4);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,2),
            24px 0px 0px 0px rgba(0,0,0,0.2);

        }
        75%{ background-color: rgba(0,0,0, 0.4);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,0.2),
            24px 0px 0px 0px rgba(0,0,0,2);

        }
    }

    @keyframes line{
        0%{

            background-color: rgba(0,0,0, 1);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,0.2),
            24px 0px 0px 0px rgba(0,0,0,0.2);

        }
        25%{
            background-color: rgba(0,0,0, 0.4);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,2),
            24px 0px 0px 0px rgba(0,0,0,0.2);

        }
        75%{ background-color: rgba(0,0,0, 0.4);
            box-shadow: 12px 0px 0px 0px rgba(0,0,0,0.2),
            24px 0px 0px 0px rgba(0,0,0,2);

        }
    }
</style>
<style>
    /* ── Chat window redesign (overrides the rules above) ── */
    main.content .card { border: 0; border-radius: 18px; overflow: hidden; box-shadow: 0 10px 30px rgba(15, 23, 42, .10); }
    .chat-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 14px 20px; background: #fff; border-bottom: 1px solid #eef0f4; }
    .chat-header-info { display: flex; align-items: center; gap: 12px; min-width: 0; }
    .chat-avatar { width: 44px; height: 44px; border-radius: 50%; object-fit: cover; border: 2px solid #f5b301; flex-shrink: 0; }
    .chat-name { display: block; font-size: 16px; line-height: 1.2; color: #1a1a2e; }
    .chat-status { display: inline-flex; align-items: center; gap: 6px; font-size: 12px; color: #16a34a; }
    .chat-status-dot { width: 8px; height: 8px; border-radius: 50%; background: #16a34a; display: inline-block; }
    .chat-header-actions { display: flex; align-items: center; gap: 10px; flex-shrink: 0; }
    .chat-timer { display: inline-flex; align-items: center; gap: 6px; padding: 6px 12px; border-radius: 999px; background: #f3f4f8; color: #444; font-size: 13px; font-weight: 500; white-space: nowrap; }
    .chat-header .chat-end-btn, .chat-header a.chat-end-btn { padding: 7px 20px; border-radius: 999px; border: 1.5px solid #e11d48; color: #e11d48; background: #fff; font-weight: 600; font-size: 14px; box-shadow: none; }
    .chat-header .chat-end-btn:hover { background: #e11d48; color: #fff; }
    main.content .card > .row { margin: 0; }
    main.content .card, main.content .card > .row { min-height: 0; height: auto; }
    main.content .card { margin-bottom: 40px; }

    .chat-body { display: flex; flex-direction: column; background: #fff; }
    .chat-box {
        height: clamp(320px, calc(100vh - 360px), 620px);
        display: flex; flex-direction: column; gap: 10px;
        padding: 20px; margin: 0; border-radius: 0; background: transparent;
        background: #f6f7fb; overflow-y: auto; scroll-behavior: smooth;
        scrollbar-width: none; -ms-overflow-style: none; /* scrollbar hidden, still scrollable */
    }
    .chat-box::-webkit-scrollbar { display: none; width: 0; height: 0; }
    .chat-box .chat-message { margin: 0; display: flex; background: transparent; box-shadow: none; border-radius: 0; }
    .chat-box .chat-message.assistant { justify-content: flex-start; }
    .chat-box .chat-message.user { justify-content: flex-end; }
    .chat-box .chat-message p {
        display: block; max-width: 78%; margin: 0; padding: 11px 16px; font-size: 15px; line-height: 1.55;
        white-space: pre-wrap; overflow-wrap: anywhere; box-shadow: 0 1px 3px rgba(15, 23, 42, .08);
    }
    .chat-box .chat-message.assistant p { background: #fff; color: #1f2937 !important; border-radius: 4px 18px 18px 18px; }
    .chat-box .chat-message.user p { background: linear-gradient(135deg, #5b8def, #3b6fe0); color: #fff; border-radius: 18px 18px 4px 18px; }
    /* typing indicator: one clean bubble (the old markup nested <p> inside <p>, which rendered as empty pill fragments) */
    .typing-bubble { display: inline-flex; align-items: center; gap: 10px; padding: 11px 18px; background: #fff; border-radius: 4px 18px 18px 18px; box-shadow: 0 1px 3px rgba(15, 23, 42, .08); }
    .typing-text { font-size: 13px; color: #6b7280; }
    .typing-dots { display: inline-flex; align-items: center; gap: 4px; }
    .typing-dots i { width: 6px; height: 6px; border-radius: 50%; background: #9ca3af; display: block; animation: typingBounce 1.2s infinite ease-in-out; }
    .typing-dots i:nth-child(2) { animation-delay: .15s; }
    .typing-dots i:nth-child(3) { animation-delay: .3s; }
    @keyframes typingBounce { 0%, 60%, 100% { transform: translateY(0); opacity: .45; } 30% { transform: translateY(-4px); opacity: 1; } }

    .chat-composer { display: flex; align-items: center; gap: 10px; padding: 14px 20px; background: #fff; border-top: 1px solid #eef0f4; }
    .chat-composer .form-control { flex: 1; height: 46px; border-radius: 999px; border: 1px solid #e2e5ec; padding: 0 20px; box-shadow: none; }
    .chat-composer .form-control:focus { border-color: #f5b301; box-shadow: 0 0 0 3px rgba(245, 179, 1, .18); }
    .chat-composer .btn-chat { height: 46px; padding: 0 28px; border-radius: 999px; font-weight: 700; }

    @media (max-width: 767.98px) {
        .chat-header { padding: 10px 14px; flex-wrap: wrap; }
        .chat-header-actions { width: 100%; justify-content: space-between; }
        .chat-box { padding: 14px; height: clamp(280px, calc(100vh - 340px), 560px); }
        .chat-box .chat-message p { max-width: 88%; font-size: 14px; }
        .chat-composer { padding: 10px 14px; }
        .chat-composer .btn-chat { padding: 0 20px; }
    }
</style>
@section('content')

<div class="pt-1 pb-1 bg-red d-none d-md-block AstroDev Guru-breadcrumb">
    <div class="container">
        <div class="row afterLoginDisplay">
            <div class="col-md-12 d-flex align-items-center">
                <span style="text-transform: capitalize; ">
                    <span class="text-white breadcrumbs">
                        <a href="{{ route('front.home') }}" style="color:white;text-decoration:none">
                            <i class="fa fa-home font-18"></i>
                        </a>
                        <i class="fa fa-chevron-right"></i>
                        <span class="breadcrumbtext">Chat</span>
                    </span>
                </span>
            </div>
        </div>
    </div>
</div>

<div id="typing-loader" style="display: none;">
    <p class="p">Astrologer Thinking</p>
    <div class="typing-loader"></div>
</div>

<main class="content">
    <div class="container p-0">
        <h1 class="h3 mb-3 mt-5 ml-4">Chat</h1>
        <div class="card ">
            <div class="row g-0">
                <div class="col-12 col-lg-12 col-xl-12">
                    <div class="chat-header">
                        <div class="chat-header-info">
                            <img src="{{asset($astrologer->image)}}" class="chat-avatar" alt="{{$astrologer->name}}">
                            <div>
                                <strong class="chat-name">{{$astrologer->name}}</strong>
                                <span class="chat-status"><i class="chat-status-dot"></i>Online</span>
                            </div>
                        </div>

                        <div id="timerContainer" class="chat-header-actions">
                            <div class="chat-timer"><i class="fa-regular fa-clock"></i> Remaining Time: <span id="countdownTimer">00:00</span></div>
                            <form id="endChatForm" class="d-inline-block m-0" method="POST" action="{{ route('store.ai.chat.history') }}">
                                @csrf
                                <input type="hidden" name="chatDuration" id="chatDuration" value="{{ $chatDuration }}">
                                <input type="hidden" name="astrologer_id" id="astrologer_id" value="{{ @$astrologerId }}">
                                <input type="hidden" name="actualDuration" id="actualDuration" value="0">
                                <input type="hidden" name="session_token" id="session_token" value="{{ $sessionToken }}">
                                <button type="button" class="btn chat-end-btn" id="endChat">End</button>
                            </form>
                            <a href="{{route('ai.chat.list')}}" class="leaveBtn btn chat-end-btn" style="display: none;">Leave</a>
                        </div>
                    </div>
                </div>

                <div class="position-relative col-12 p-0">
                    <div class="chat-body">
                        <div class="chat-box" id="chat-box">
                        </div>
                        <form id="chat-form" class="chat-composer">
                            <input type="text" id="message" name="message" class="form-control" placeholder="Type your message here..." autocomplete="off" required>
                            <button type="submit" class="btn btn-chat" id="send-btn">Send</button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>
<!-- Confirmation Modal -->
<div class="modal fade" id="confirmationModal" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="exampleModalLabel">Confirmation</h5>
                <button type="button" class="close" id="closeModal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <div class="modal-body">
                <p>Are you sure you want to leave? Your chat will be ended.</p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" id="cancelLeave">No</button>
                <button type="button" class="btn btn-danger" id="confirmLeave">Yes</button>
            </div>
        </div>
    </div>
</div>
@endsection
@section('scripts')

<script>
    document.addEventListener("DOMContentLoaded", function() {
        $('.leaveBtn').hide();
        // The server owns the clock: the page only displays it. remainingSeconds comes from
        // the paid session row (started_at / validated_till), so a refresh, a second tab or
        // clearing localStorage can never reset or extend the timer.
        let initialDuration = {{ $chatDuration }} * 60;
        let duration = {{ (int) $remainingSeconds }};
        let sessionEnded = false;
        const sessionStatusUrl = "{{ route('ai.chat.session.status') }}?session={{ $sessionToken }}";

        const countdownTimer = document.getElementById("countdownTimer");
        const actualDurationInput = document.getElementById("actualDuration");

        function renderTimer() {
            const minutes = Math.floor(duration / 60);
            const seconds = duration % 60;
            countdownTimer.textContent = (minutes < 10 ? "0" + minutes : minutes) + ":" + (seconds < 10 ? "0" + seconds : seconds);
        }

        const interval = setInterval(function() {
            renderTimer();
            if (duration <= 0) {
                clearInterval(interval);
                countdownTimer.textContent = "00:00";
                submitForm(initialDuration, 'timeup');
            }
            duration--;
        }, 1000);

        // Re-sync with the server clock every 20s (and drop the page if the session is already over).
        setInterval(function() {
            if (sessionEnded) { return; }
            fetch(sessionStatusUrl, { headers: { 'X-Requested-With': 'XMLHttpRequest' } })
                .then(function(r) { return r.json(); })
                .then(function(d) {
                    if (d && d.session) {
                        duration = d.session.remaining_seconds;
                        if (d.session.status !== 'active' && !sessionEnded) {
                            submitForm(0, 'timeup');
                        }
                    }
                })
                .catch(function() {});
        }, 20000);

        // Event listener for the End button
        document.getElementById("endChat").addEventListener("click", function() {
            clearInterval(interval); // Stop the countdown
            countdownTimer.textContent = "00:00"; // Set display to 00:00
            submitForm(0);
        });

        let isLeaving = false; // Flag to track if the user has confirmed leaving

        // Message shown in the chat when the session closes. When the paid time frame runs out the
        // customer is told which time frame it was and how to carry on.
        const isFreeSession = @json($isFreeSession ?? false);

        // Polite nudge with a wallet button, shown once the time frame is over (always after the
        // free chat, since the next chat is paid).
        function showWalletPrompt() {
            Swal.fire({
                icon: 'info',
                title: isFreeSession ? 'Your free chat has ended' : 'Your chat time is over',
                html: isFreeSession
                    ? 'We hope you enjoyed your free 5 minutes with our astrologer! \ud83d\ude4f<br>To keep chatting, please add some balance to your wallet and start a new chat.'
                    : 'Your chat time is over. To continue, please add balance to your wallet and start a new chat.',
                showCancelButton: true,
                confirmButtonText: 'Go to Wallet',
                cancelButtonText: 'Maybe later',
                allowOutsideClick: false
            }).then(function(r) {
                if (r.isConfirmed) { window.location.href = "{{ route('front.walletRecharge') }}"; }
            });
        }

        function endMessage(reason) {
            const mins = Math.round(initialDuration / 60);
            if (isFreeSession && reason === 'timeup') {
                return 'Your free ' + mins + ' minute chat has ended. Add balance to your wallet to continue chatting.';
            }
            if (reason === 'timeup') {
                return 'Your chat has ended. The ' + mins + ' minute time frame you paid for is over. To continue, add balance to your wallet and start a new chat.';
            }
            return 'Chat ended!';
        }

        function submitForm(usedDuration, reason) {
            if (sessionEnded) { return; }
            sessionEnded = true;
            // usedDuration is informational only; the server bills from its own clock.
            actualDurationInput.value = usedDuration;
            const formData = new FormData(document.getElementById("endChatForm"));
            // Use fetch to submit the form
            fetch(document.getElementById("endChatForm").action, {
                method: 'POST',
                body: formData,
                headers: {
                    'X-Requested-With': 'XMLHttpRequest'
                }
            })
            .then(response => {
                console.log('Response status:', response.status);
                return response.text();
            })
            .then(data => {
                try {
                    // Attempt to parse the JSON
                    const jsonData = JSON.parse(data);
                    toastr.success(jsonData.message);
                    document.getElementById("endChat").style.display = "none"; 
                    $('.leaveBtn').show();
                    // document.getElementById("chat-form").style.display = "none"; // Hide the chat-form
                    // const endChatButton = document.getElementById("endChat");
                    // if (endChatButton) {
                    //     endChatButton.disabled = true;
                    // }
                    // Disable all form elements inside the chat-form
                    const chatFormElements = document.getElementById("chat-form").querySelectorAll('input, button, select, textarea');
                    chatFormElements.forEach(element => {
                        element.disabled = true;
                    });

                    const messageElement = document.createElement('div');
                    messageElement.className = "alert alert-danger";
                    messageElement.textContent = endMessage(reason);
                    messageElement.style.width = "100%";
                    messageElement.style.textAlign = "center";
                    messageElement.style.marginBottom = "15px";
                    // Only nudge when the wallet is low (under 150); a healthy balance needs no prompt.
                    if ((reason === 'timeup' || isFreeSession) && Number(jsonData.wallet_balance || 0) < 150) { showWalletPrompt(); }
                    // Insert the message element before the chat form
                    document.getElementById("chat-form").parentNode.insertBefore(messageElement, document.getElementById("chat-form"));
                } catch (e) {
                    console.error('Error parsing JSON:', e);
                    console.log('Response data:', data); // Log the raw response
                    toastr.error('An error occurred while processing the response.');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                toastr.error('An error occurred while submitting the form. Please try again.');
            });
        }

        // Function to check if the route exists
        function checkRouteAndNavigate(url) {
            fetch(url, { method: 'HEAD' })  // Using HEAD to only check if the URL exists
            .then(response => {
                if (response.ok) {
                    // If the route exists (status 200-299), proceed with navigation
                    window.location.href = url;
                } else {
                    console.error('Route not found, redirecting to home...');
                    window.location.href = "{{route('front.home')}}";
                }
            })
            .catch(error => {
                // If there's an error (e.g., network issue), redirect to home
                console.error('Error checking route, redirecting to home:', error);
                window.location.href = "{{route('front.home')}}";
            });
        }
        // Function to prompt the user with a confirmation alert
        isLeaving = false;
        function showConfirmation(event) {
            if (!sessionEnded && !isLeaving) {
                event.preventDefault();
                // Show SweetAlert to confirm navigation
                Swal.fire({
                    title: 'Are you sure?',
                    text: 'You have an active chat. Do you want to end the chat and leave?',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonText: 'Yes, leave',
                    cancelButtonText: 'No, stay'
                }).then((result) => {

                    if (result.isConfirmed) {
                        // User confirmed to leave; end (and bill) the session before leaving
                        submitForm(0);
                        isLeaving = true; // Set flag to allow the navigation to proceed
                        const targetUrl = event.target.href;
                        checkRouteAndNavigate(targetUrl);
                    }else {
                        isLeaving = false;
                    }
                });
            }
        }
        // Function to handle the "beforeunload" event (when trying to refresh or navigate away from the page)
        window.addEventListener('beforeunload', function(event) {
            if (!isLeaving) {
                event.preventDefault();
                event.returnValue = 'You have unsaved changes. Are you sure you want to leave?';
            }
        });

        // Intercept clicks on anchor (<a>) elements
            document.querySelectorAll('a').forEach(function(anchor) {
                anchor.addEventListener('click', showConfirmation);
            });

        });
    </script>

    <?php
    $userName = '';
    if (authcheck()) {
        $userName = authcheck()['name'];

    }
    ?>
    <script type="text/javascript">
        $(document).ready(function () {

            const userName = '<?php echo htmlspecialchars($userName, ENT_QUOTES, "UTF-8"); ?>';
            showLoader();

            function sendGreeting() {
                // A fixed, English opening line for every new chat — not an
                // AI-generated greeting, so it's always the same wording and
                // never drifts into another language or gets the user's
                // name wrong.
                hideLoader();
                processMessageSequentially("Om Namah Shivaya !\n\nWhat would you like to ask?");
            }

            // Phase 3: if this customer already has prior messages with this
            // astrologer, show that history instead of re-greeting every time
            // the chat page is opened.
            $.ajax({
                url: '{{ route("ai.conversation.history") }}',
                type: 'GET',
                data: { astrologerId: {{ $astrologerId }} },
                success: function (response) {
                    hideLoader();
                    if (response.messages && response.messages.length > 0) {
                        response.messages.forEach(function (m) {
                            const role = m.sender_type === 'ai' ? 'assistant' : 'user';
                            const text = role === 'assistant' ? stripMarkdown(m.message) : m.message;
                            appendMessage(role, escapeHtml(text));
                        });
                    } else {
                        showLoader();
                        sendGreeting();
                    }
                },
                error: function () {
                    hideLoader();
                    sendGreeting();
                }
            });

            $('#chat-form').on('submit', function (e) {
                e.preventDefault();

                const message = $('#message').val().trim();

                if (message) {
                    appendMessage('user', escapeHtml(message));
                    showLoader();
                    $.ajax({
                        url: '{{route("ask.chatgpt")}}',
                        type: 'POST',
                        data: {
                            _token: $('meta[name="csrf-token"]').attr('content'),
                            message: message,
                            astrologerId :{{$astrologerId}},
                            language: getSelectedLanguage()
                        },
                        success: function (response) {
                            hideLoader();
                            if (response.message) {
                                processMessageSequentially(response.message);
                            } else {
                                console.error('Response message is undefined');
                                appendMessage('assistant', 'Something went wrong. Please try again.');
                            }
                        },
                        error: function (xhr, status, error) {
                            console.error('Error occurred:', error);
                            hideLoader();
                            if (xhr.status === 402 && xhr.responseJSON && xhr.responseJSON.message) {
                                appendMessage('assistant', xhr.responseJSON.message);
                            } else {
                                appendMessage('assistant', 'Something went wrong. Please try again.');
                            }
                        }
                    });
                    $('#message').val('');
                }
            });

            // The AI's replies come back with markdown formatting
            // (**bold**, _italic_, `code`, # headers) but the chat bubbles
            // render it as plain text character-by-character, so the raw
            // markup characters were showing up literally instead of being
            // stripped or rendered. Strip them here so only the plain
            // wording is ever displayed.
            function stripMarkdown(text) {
                return text
                    .replace(/\*\*(.*?)\*\*/g, '$1')
                    .replace(/__(.*?)__/g, '$1')
                    .replace(/\*(.*?)\*/g, '$1')
                    .replace(/_(.*?)_/g, '$1')
                    .replace(/`{1,3}([^`]*)`{1,3}/g, '$1')
                    .replace(/^#{1,6}\s+/gm, '');
            }

            async function processMessageSequentially(text) {
                text = stripMarkdown(text);
                const paragraphs = text.split("\n\n");  // Split text into paragraphs based on double new lines (or you can adjust the delimiter)
                // Process each paragraph one by one
                for (let paragraph of paragraphs) {
                    // Add each paragraph with a typewriter effect
                    await appendMessageWithTypewriterEffect('assistant', paragraph);
                }
            }

            async function appendMessageWithTypewriterEffect(role, text) {
                const chatBox = $('#chat-box');
                const messageHtml = $(`<div class="chat-message ${role}"><p></p></div>`);
                // Append the new message div to the chat box
                chatBox.append(messageHtml);
                chatBox.scrollTop(chatBox[0].scrollHeight);
                let index = 0;
                const messageParagraph = messageHtml.find('p');  // Find the <p> element inside the div
                    $('#send-btn').prop('disabled', true);
                    // Typewriter effect: reveal one character at a time. Scrolling on
                    // every tick (not just at the end) keeps the growing reply in view
                    // instead of leaving whatever was on screen before it — otherwise
                    // a long reply types out entirely below the visible area.
                    while (index < text.length) {
                        messageParagraph.text(messageParagraph.text() + text[index]);  // Update the text of the <p> tag
                            index++;
                            chatBox.scrollTop(chatBox[0].scrollHeight);
                            await new Promise(resolve => setTimeout(resolve, 25)); // Adjust speed here (50ms per character)
                        }
                        $('#send-btn').prop('disabled', false);
                    }

                    function appendMessage(role, text) {
                        const messageHtml = `
                            <div class="chat-message ${role}">
                                <p>${text}</p>
                            </div>
                        `;
                        $('#chat-box').append(messageHtml);
                        $('#chat-box').scrollTop($('#chat-box')[0].scrollHeight);
                    }

                    // Function to show the loader
                    function showLoader() {
                        const endChatButton = document.getElementById("send-btn");
                        if (endChatButton) {
                            endChatButton.disabled = true;
                        }
                        if ($('#loader-message').length === 0) {
                            const messageHtml1 = `
                                <div class="chat-message assistant" id="loader-message">
                                    <div class="typing-bubble">
                                        <span class="typing-text">Astrologer Thinking</span>
                                        <span class="typing-dots"><i></i><i></i><i></i></span>
                                    </div>
                                </div>
                            `;
                            $('#chat-box').append(messageHtml1);
                            $('#chat-box').scrollTop($('#chat-box')[0].scrollHeight); // Scroll to bottom
                        }
                    }

                    // Function to hide the loader
                    function hideLoader() {
                        $('#loader-message').remove(); // Remove the loader element from the DOM
                        // showLoader() always disables the send button; hideLoader() must
                        // always be the one to undo that, on every path (success, empty
                        // response, or error) — otherwise a single failed request leaves
                        // the button permanently disabled with no way to recover.
                        const sendButton = document.getElementById('send-btn');
                        if (sendButton) {
                            sendButton.disabled = false;
                        }
                    }


                    function formatBashCode(text) {
                        return text.replace(/```bash([\s\S]*?)```/g, function (match, code) {
                            return `
                        <div class="code-block">
                            <span class="bash-label"> </span>
                            <button class="copy-btn" onclick="copyToClipboard(this)">Copy</button>
                            <pre>${code.trim()}</pre>
                        </div>
                        `;
                        });
                    }

                    function escapeHtml(text) {
                        return text.replace(/</g, "&lt;").replace(/>/g, "&gt;");
                    }

                    function copyToClipboard(button) {
                        const codeBlock = $(button).siblings('pre').text();
                        navigator.clipboard.writeText(codeBlock).then(function () {
                            $(button).text('Copied!');
                            setTimeout(() => {
                                $(button).text('Copy');
                            }, 2000);
                        }).catch(function (error) {
                            console.error('Copy failed:', error);
                        });
                    }
                });

                // function showLoader() {
                //     document.getElementById('loader').style.display = 'flex';
                //     document.body.classList.add('loader-active'); // Disable background interaction
                // }

                // function hideLoader() {
                //     document.getElementById('loader').style.display = 'none';
                //     document.body.classList.remove('loader-active'); // Enable background interaction
                // }
            </script>



            @endsection
