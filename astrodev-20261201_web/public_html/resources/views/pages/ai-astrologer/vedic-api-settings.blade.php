@extends('../layout/' . $layout)

@section('subhead')
<title>Vedic API Settings</title>
@endsection

<meta name="csrf-token" content="{{ csrf_token() }}">

@section('subcontent')
<div class="loader"></div>
<h2 class="intro-y text-lg font-medium mt-10">AI Astrologer &raquo; Vedic API Settings</h2>

<div class="intro-y box p-5 mt-5" style="max-width:640px;">
    <div id="error-message" class="text-danger" style="display:none;"></div>

    <div class="mb-4">
        <label class="form-label">API Key</label>
        <input type="text" class="form-control" value="{{ $settings['api_key_masked'] }}" disabled>
        <small class="text-muted">To rotate the key itself, update it directly on the server — it is never editable or shown in full here.</small>
    </div>

    <form id="vedicApiSettingsForm">
        @csrf
        <div class="mb-4">
            <label class="form-label">Provider</label>
            <input type="text" name="provider" class="form-control" value="{{ $settings['provider'] }}" maxlength="255">
        </div>

        <div class="mb-4">
            <label class="form-label">Base URL</label>
            <input type="text" name="base_url" class="form-control" value="{{ $settings['base_url'] }}" maxlength="255">
        </div>

        <div class="mb-4 form-check form-switch">
            <input class="form-check-input" type="checkbox" id="vedicStatus" name="status" value="1" {{ $settings['status'] ? 'checked' : '' }}>
            <label class="form-check-label" for="vedicStatus">Vedic API Enabled</label>
            <div><small class="text-muted">When off, the AI Astrologer pipeline will treat the Vedic API as unavailable instead of calling it.</small></div>
        </div>

        <button type="submit" class="btn btn-primary shadow-md mr-2">Save Settings</button>
        <button type="button" id="testVedicApiBtn" class="btn btn-outline-secondary shadow-md">Test Vedic API Connection</button>
    </form>

    <div id="testResultMsg" class="mt-3"></div>
</div>
@endsection

@section('script')
<script>
    var spinner = $('.loader');
    $(window).on('load', function() { $('.loader').hide(); });

    jQuery(function() {
        jQuery('#vedicApiSettingsForm').submit(function(e) {
            e.preventDefault();
            spinner.show();
            jQuery('#error-message').html('').hide();

            jQuery.ajax({
                type: 'POST',
                url: "{{ route('ai.astrologer.vedic.api.settings.save') }}",
                data: jQuery(this).serialize(),
                dataType: 'JSON',
                success: function(response) {
                    spinner.hide();
                    toastr.success(response.success);
                },
                error: function(xhr) {
                    spinner.hide();
                    jQuery('#error-message').html('<p>Something went wrong while saving settings.</p>').show();
                }
            });
        });

        jQuery('#testVedicApiBtn').click(function() {
            spinner.show();
            jQuery('#testResultMsg').html('');
            jQuery.ajax({
                type: 'POST',
                url: "{{ route('ai.astrologer.vedic.api.settings.test') }}",
                data: { _token: "{{ csrf_token() }}" },
                dataType: 'JSON',
                complete: function(xhr) {
                    spinner.hide();
                    var res = xhr.responseJSON || {};
                    if (res.success) {
                        jQuery('#testResultMsg').html('<div class="alert alert-success">' + res.success + '</div>');
                    } else {
                        jQuery('#testResultMsg').html('<div class="alert alert-danger">' + (res.error || 'Unable to connect to Vedic Astrology API.') + '</div>');
                    }
                }
            });
        });
    });
</script>
@endsection
