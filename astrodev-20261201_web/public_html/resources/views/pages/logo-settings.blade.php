@extends('../layout/' . $layout)

@section('subhead')
    <title>Logo Settings</title>
@endsection

@section('subcontent')
    <div class="loader"></div>
    <div class="grid grid-cols-12 gap-6 mt-5">
        <div class="intro-y col-span-12 mt-2">
            <div class="intro-y box">
                <div class="flex flex-col sm:flex-row items-center p-5 border-b border-slate-200/60 dark:border-darkmode-400">
                    <h2 class="font-medium text-base mr-auto">Logo Settings</h2>
                </div>
                <form method="POST" enctype="multipart/form-data" id="logo-form">
                    @csrf
                    <div class="p-5">
                        <p class="text-slate-500 mb-4">
                            This logo is used everywhere: admin panel, website, astrologer panel, login pages,
                            favicon, invoices/PDF reports and emails. Changing it here updates all of them.
                        </p>
                        <div class="sm:grid grid-cols-2 gap-6">
                            <div>
                                <label class="form-label">Current Logo</label>
                                <div class="border rounded p-4 text-center">
                                    <img id="logo-preview" src="{{ $logo ? '/' . ltrim($logo, '/') : '' }}"
                                        style="max-height:150px;max-width:100%;" alt="Current logo">
                                </div>
                            </div>
                            <div class="mt-4 sm:mt-0">
                                <label class="form-label">Upload New Logo<span class="color-red font-weight-bold">*</span></label>
                                <input type="file" id="logo" name="logo" class="form-control"
                                    accept="image/png,image/jpeg,image/webp,image/gif,image/svg+xml" required>
                                <div class="text-slate-500 text-xs mt-1">PNG, JPG, WEBP, GIF or SVG. Max 2 MB. Square image (e.g. 512x512) works best.</div>
                                <div class="text-danger print-logo-error-msg mt-2" style="display:none"><ul></ul></div>
                            </div>
                        </div>
                        <div class="mt-5">
                            <button type="submit" class="btn btn-primary shadow-md mr-2">Update Logo</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
@endsection

@section('script')
    <script type="text/javascript">
        var spinner = $('.loader');

        $(window).on('load', function() {
            $('.loader').hide();
        });

        $('#logo').on('change', function() {
            var f = this.files[0];
            if (f) {
                $('#logo-preview').attr('src', URL.createObjectURL(f));
            }
        });

        $('#logo-form').on('submit', function(e) {
            e.preventDefault();
            spinner.show();
            $('.print-logo-error-msg').hide();
            $.ajax({
                type: 'POST',
                url: "{{ route('update-logo') }}",
                data: new FormData(this),
                dataType: 'JSON',
                processData: false,
                contentType: false,
                success: function(data) {
                    spinner.hide();
                    if (data.error) {
                        showErrors(data.error);
                    } else {
                        toastr.success(data.success);
                        // Reload so sidebar/top-bar/favicon pick up the new logo.
                        setTimeout(function() { location.reload(); }, 800);
                    }
                },
                error: function(xhr) {
                    spinner.hide();
                    var err = (xhr.responseJSON && xhr.responseJSON.error) || {logo: ['Upload failed. Please try again.']};
                    showErrors(err);
                }
            });
        });

        function showErrors(errors) {
            var ul = $('.print-logo-error-msg').find('ul').empty();
            $.each(errors, function(k, msgs) {
                $.each(msgs, function(i, m) { ul.append('<li>' + $('<div>').text(m).html() + '</li>'); });
            });
            $('.print-logo-error-msg').show();
        }
    </script>
@endsection
