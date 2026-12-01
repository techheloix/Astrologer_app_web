@extends('../layout/' . $layout)

@section('subhead')
<title>AstrologyAPI Settings</title>
@endsection

<meta name="csrf-token" content="{{ csrf_token() }}">

@section('subcontent')
<div class="loader"></div>
<h2 class="intro-y text-lg font-medium mt-10">AI Astrologer &raquo; AstrologyAPI Settings</h2>

<div class="intro-y box p-5 mt-5" style="max-width:640px;">
    <div id="error-message" class="text-danger" style="display:none;"></div>

    <div class="mb-4">
        <label class="form-label">User ID</label>
        <input type="text" class="form-control" value="{{ $settings['user_id_masked'] }}" disabled>
    </div>
    <div class="mb-4">
        <label class="form-label">API Key</label>
        <input type="text" class="form-control" value="{{ $settings['api_key_masked'] }}" disabled>
        <small class="text-muted">To rotate User ID / API Key, update them directly on the server — they are never editable or shown in full here.</small>
    </div>

    <form id="astrologyApiSettingsForm">
        @csrf
        <div class="mb-4">
            <label class="form-label">Base URL</label>
            <input type="text" name="base_url" class="form-control" value="{{ $settings['base_url'] }}" maxlength="255">
        </div>

        <div class="mb-4 form-check form-switch">
            <input class="form-check-input" type="checkbox" id="astrologyApiStatus" name="status" value="1" {{ $settings['status'] ? 'checked' : '' }}>
            <label class="form-check-label" for="astrologyApiStatus">AstrologyAPI Enabled</label>
            <div><small class="text-muted">When off, the AI Astrologer pipeline treats AstrologyAPI as unavailable instead of calling it.</small></div>
        </div>

        <hr>
        <h3 class="text-base font-medium mb-3">Provider Selection</h3>

        <div class="mb-4">
            <label class="form-label">Active Provider</label>
            <select name="active_provider" class="form-control">
                <option value="vedic" @if($settings['active_provider'] === 'vedic') selected @endif>VedicAstroAPI</option>
                <option value="astrologyapi" @if($settings['active_provider'] === 'astrologyapi') selected @endif>AstrologyAPI.com</option>
            </select>
            <small class="text-muted">This is the provider the AI Astrologer pipeline calls first for every astrology question.</small>
        </div>

        <div class="mb-4 form-check form-switch">
            <input class="form-check-input" type="checkbox" id="fallbackEnabled" name="fallback_enabled" value="1" {{ $settings['fallback_enabled'] ? 'checked' : '' }}>
            <label class="form-check-label" for="fallbackEnabled">Fall back to the other provider on failure</label>
            <div><small class="text-muted">Only used when the active provider can't supply something needed (e.g. an endpoint outside its plan, or a temporary outage) — it never runs otherwise.</small></div>
        </div>

        <button type="submit" class="btn btn-primary shadow-md mr-2">Save Settings</button>
        <button type="button" id="testAstrologyApiBtn" class="btn btn-outline-secondary shadow-md">Test AstrologyAPI Connection</button>
    </form>

    <div id="testResultMsg" class="mt-3"></div>
</div>
@endsection

@section('script')
<script>
    var spinner = $('.loader');
    $(window).on('load', function() { $('.loader').hide(); });

    jQuery(function() {
        jQuery('#astrologyApiSettingsForm').submit(function(e) {
            e.preventDefault();
            spinner.show();
            jQuery('#error-message').html('').hide();

            jQuery.ajax({
                type: 'POST',
                url: "{{ route('ai.astrologer.astrology.api.settings.save') }}",
                data: jQuery(this).serialize(),
                dataType: 'JSON',
                success: function(response) {
                    spinner.hide();
                    toastr.success(response.success);
                },
                error: function(xhr) {
                    spinner.hide();
                    if (xhr.responseJSON && xhr.responseJSON.errors) {
                        var errors = xhr.responseJSON.errors;
                        var errorMessageDiv = jQuery('#error-message');
                        errorMessageDiv.html('');
                        for (var key in errors) {
                            errorMessageDiv.append('<p>' + errors[key][0] + '</p>');
                        }
                        errorMessageDiv.show();
                    } else {
                        jQuery('#error-message').html('<p>Something went wrong while saving settings.</p>').show();
                    }
                }
            });
        });

        jQuery('#testAstrologyApiBtn').click(function() {
            spinner.show();
            jQuery('#testResultMsg').html('');
            jQuery.ajax({
                type: 'POST',
                url: "{{ route('ai.astrologer.astrology.api.settings.test') }}",
                data: { _token: "{{ csrf_token() }}" },
                dataType: 'JSON',
                complete: function(xhr) {
                    spinner.hide();
                    var res = xhr.responseJSON || {};
                    if (res.success) {
                        jQuery('#testResultMsg').html('<div class="alert alert-success">' + res.success + '</div>');
                    } else {
                        jQuery('#testResultMsg').html('<div class="alert alert-danger">' + (res.error || 'Unable to connect to AstrologyAPI.') + '</div>');
                    }
                }
            });
        });
    });
</script>
@endsection
