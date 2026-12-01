@extends('../layout/' . $layout)

@section('subhead')
<title>AI Provider Settings</title>
@endsection

<meta name="csrf-token" content="{{ csrf_token() }}">

@section('subcontent')
<div class="loader"></div>
<h2 class="intro-y text-lg font-medium mt-10">AI Astrologer &raquo; AI Provider Settings</h2>

<div class="intro-y box p-5 mt-5" style="max-width:640px;">
    <div id="error-message" class="text-danger" style="display:none;"></div>

    <div class="mb-4">
        <label class="form-label">API Key</label>
        <input type="text" class="form-control" value="{{ $settings['api_key_masked'] }}" disabled>
        <small class="text-muted">To rotate the key itself, update it directly on the server — it is never editable or shown in full here.</small>
    </div>

    <form id="aiProviderSettingsForm">
        @csrf
        <div class="mb-4">
            <label class="form-label">Provider</label>
            <input type="text" name="provider" class="form-control" value="{{ $settings['provider'] }}" maxlength="255">
        </div>

        <div class="mb-4">
            <label class="form-label">Model</label>
            <input type="text" name="model" class="form-control" value="{{ $settings['model'] }}" maxlength="100">
        </div>

        <div class="mb-4">
            <label class="form-label">Temperature (0 - 2)</label>
            <input type="number" step="0.1" min="0" max="2" name="temperature" class="form-control" value="{{ $settings['temperature'] }}">
        </div>

        <div class="mb-4">
            <label class="form-label">Max Tokens</label>
            <input type="number" min="1" max="4000" name="max_tokens" class="form-control" value="{{ $settings['max_tokens'] }}">
        </div>

        <div class="mb-4 form-check form-switch">
            <input class="form-check-input" type="checkbox" id="aiStatus" name="status" value="1" {{ $settings['status'] ? 'checked' : '' }}>
            <label class="form-check-label" for="aiStatus">AI Provider Enabled</label>
            <div><small class="text-muted">When off, AI Astrologer chat replies with a temporarily-unavailable message instead of calling OpenAI.</small></div>
        </div>

        <button type="submit" class="btn btn-primary shadow-md mr-2">Save Settings</button>
    </form>
</div>
@endsection

@section('script')
<script>
    var spinner = $('.loader');
    $(window).on('load', function() { $('.loader').hide(); });

    jQuery(function() {
        jQuery('#aiProviderSettingsForm').submit(function(e) {
            e.preventDefault();
            spinner.show();
            jQuery('#error-message').html('').hide();

            jQuery.ajax({
                type: 'POST',
                url: "{{ route('ai.astrologer.ai.provider.settings.save') }}",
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
    });
</script>
@endsection
