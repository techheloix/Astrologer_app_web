@extends('../layout/' . $layout)

@section('subhead')
@endsection
<style>
    #error-message {
        background-color: #f8d7da;
        border: 1px solid #f5c6cb;
        padding: 10px;
        margin-bottom: 15px;
        border-radius: 5px;
    }
    .gap-6 {
        gap: 0.5rem!important;
    }
    /* This page's content is short — don't let the shared admin layout's
       min-height:100vh stretch this card down to fill the viewport. */
    #aiAstrologerEditBox {
        height: auto !important;
        min-height: 0 !important;
        align-self: flex-start;
    }
</style>
<meta name="csrf-token" content="{{ csrf_token() }}">

@section('subcontent')
<div class="loader"></div>
<form id="editaiastrologer" method="POST" enctype="multipart/form-data">
    @csrf
    <div class="grid grid-cols-12 gap-6 mt-5">
        <div class="intro-y col-span-12 overflow-auto lg:overflow-visible ">
        </div>
    </div>
    <div id="error-message" class="text-danger" style="display: none;"></div>

    <div id="aiAstrologerEditBox" class="intro-y box  pt-5 mt-5">
        <div id="link-tab" class="p-3">
            <button type="submit"class="btn btn-primary shadow-md mr-2 d-inline addbtn">Update
            </button>
            <ul class="nav nav-link-tabs" role="tablist">
                <li id="example-1-tab" class="nav-item flex-1" role="presentation">
                    <button class="nav-link w-full py-2 active" data-tw-toggle="pill" data-tw-target="#example-tab-1"
                    type="button" role="tab" aria-controls="example-tab-1" aria-selected="true">
                    Personal Detail</button>
                </li>
                <li id="example-2-tab" class="nav-item flex-1" role="presentation">
                    <button class="nav-link w-full py-2" data-tw-toggle="pill" data-tw-target="#example-tab-2"
                    type="button" role="tab" aria-controls="example-tab-2" aria-selected="false">
                    Skill Detail</button>
                </li>
                <li id="example-3-tab" class="nav-item flex-1" role="presentation">
                    <button class="nav-link w-full py-2" data-tw-toggle="pill" data-tw-target="#example-tab-3"
                    type="button" role="tab" aria-controls="example-tab-3" aria-selected="false">
                    AI Personality</button>
                </li>
            </ul>

            <div class="tab-content mt-5 editastrologertab">
                <div id="example-tab-1" class="tab-pane leading-relaxed active" role="tabpanel" aria-labelledby="example-1-tab">
                    <div class="input">
                        <div>
                            <label for="regular-form-1" class="form-label">Name</label>
                            <input type="text" name="name" id="name" class="form-control" value="{{@$aiAstro->name}}"
                            placeholder="AI Astrologer Name" pattern="^[a-zA-Z\s]{2,50}$" title="Name should contain only letters and be between 2 and 50 characters long." required
                            oninput="this.value = this.value.replace(/[^a-zA-Z\s]/g, '')">
                        </div>
                    </div>

                    <div class="input">
                        <div>
                            <label for="regular-form-1" class="form-label">About</label>
                            <input type="text" name="about" id="about" class="form-control"  value="{{@$aiAstro->about}}"
                            placeholder="About AI Astrologer" required>
                        </div>
                    </div>

                    <div class="intro-y col-span-12">
                        <div>
                            <label for="profile" class="form-label">Profile Image</label>
                            <img id="thumb" width="150px" src="{{asset($aiAstro->image)}}"
                            alt="Customer image" onerror="this.style.display='none';" />
                            <input type="file" class="mt-2" name="image" id="profileImage"
                            onchange="preview()" accept="image/*">
                        </div>
                    </div>

                    <div class="input mt-3">
                        <div>
                            <label for="regular-form-1" class="form-label">Display Name (optional, shown to customers)</label>
                            <input type="text" name="display_name" id="display_name" class="form-control" value="{{@$aiAstro->display_name}}">
                        </div>
                    </div>

                    <div class="input mt-3">
                        <div>
                            <label for="regular-form-1" class="form-label">Gender</label>
                            <select name="gender" id="gender" class="form-control">
                                <option value="">Select Gender</option>
                                <option value="Male" @if(@$aiAstro->gender=='Male') selected @endif>Male</option>
                                <option value="Female" @if(@$aiAstro->gender=='Female') selected @endif>Female</option>
                                <option value="Other" @if(@$aiAstro->gender=='Other') selected @endif>Other</option>
                            </select>
                        </div>
                    </div>

                    <div class="input mt-3">
                        <div>
                            <label for="regular-form-1" class="form-label">Sort Order</label>
                            <input type="number" name="sort_order" id="sort_order" class="form-control" value="{{@$aiAstro->sort_order ?? 0}}" min="0">
                        </div>
                    </div>

                    <div class="input mt-3 form-check form-switch">
                        <input class="form-check-input" type="checkbox" id="isActive" name="isActive" value="1" {{ @$aiAstro->isActive ? 'checked' : '' }}>
                        <label class="form-check-label" for="isActive">Active (visible to customers)</label>
                    </div>
                </div>
                <div id="example-tab-2" class="tab-pane leading-relaxed" role="tabpanel" aria-labelledby="example-2-tab">
                    <div class="intro-y grid grid-cols-12 gap-6 mt-5">
                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="preview mt-3">
                                @php
                                $astrologerCategoryIdArray = explode(',', $aiAstro->astrologerCategoryId);
                                @endphp
                                <label for="title" class="form-label">AI Astrologer Category</label>
                                <select name="astrologerCategoryId[]" class="form-control select2 category" multiple data-placeholder="Choose Your Category">
                                    @foreach ($astrologerCategory as $categroy)
                                    <option value={{ $categroy->id }}
                                        @if (in_array($categroy->id, $astrologerCategoryIdArray)) selected @endif>

                                        {{ $categroy->name }}
                                    </option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="preview mt-3">
                                @php
                                $primary_skillArray = explode(',', $aiAstro->primary_skill);
                                @endphp

                                <label for="title" class="form-label">Primary Skills</label>
                                <select name="primary_skill[]" class="form-control select2 primary" multiple data-placeholder="Choose Your Primary Skills">
                                    @foreach ($skills as $skill)
                                    <option value="{{ $skill->id }}"
                                        @if (in_array($skill->id, $primary_skillArray)) selected @endif>
                                        {{ $skill->name }}
                                    </option>
                                    @endforeach
                                </select>
                            </div>
                        </div>
                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="preview mt-3">
                                @php
                                $all_skillsArray = explode(',', $aiAstro->all_skills);
                                @endphp
                                <label for="title" class="form-label">All Skills</label>
                                <select name="all_skills[]" class="form-control select2 all" multiple data-placeholder="Choose Your Primary Skills">
                                    @foreach ($skills as $skill)
                                    <option value="{{ $skill->id }}"
                                        @if (in_array($skill->id, $all_skillsArray)) selected @endif>
                                        {{ $skill->name }}
                                    </option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="preview mt-3">
                                @php
                                $languagesArray = explode(',', $aiAstro->languages ?? '');
                                @endphp
                                <label for="title" class="form-label">Languages</label>
                                <select name="languages[]" class="form-control select2 languages" multiple data-placeholder="Choose Supported Languages">
                                    @foreach ($languages as $language)
                                    <option value="{{ $language->id }}"
                                        @if (in_array($language->id, $languagesArray)) selected @endif>
                                        {{ $language->languageName }}
                                    </option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="input mt-3">
                                <div>
                                    <label for="regular-form-1" class="form-label">Add Your Charge in INR(As per Minute)</label>
                                    <input type="text" name="chat_charge" id="charge" class="form-control"
                                    placeholder="Charge"
                                    value="{{@$aiAstro->chat_charge}}" pattern="\d*"
                                    inputmode="numeric" title="Charge should be a number." required
                                    oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                </div>
                            </div>
                        </div>

                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="input mt-3">
                                <div>
                                    <label for="regular-form-1" class="form-label">Add Your Charge in USD(As per Minute)</label>
                                    <input type="text" name="chat_charge_usd" id="chat_charge_usd" class="form-control"
                                    placeholder="Charge"
                                    value="{{@$aiAstro->chat_charge_usd}}" pattern="\d*"
                                    inputmode="numeric" title="Charge should be a number." required
                                    oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                </div>
                            </div>
                        </div>


                        <div class="intro-y col-span-6 md:col-span-6">
                            <div class="input mt-3">
                                <div>
                                    <label for="regular-form-1" class="form-label">Experience In Years</label>
                                    <input type="text" name="experience" id="experienceInYears"  value="{{@$aiAstro->experience}}"
                                    class="form-control" placeholder="Experience In Years" pattern="\d*"
                                    inputmode="numeric" title="Experience should be a number." required
                                    oninput="this.value = this.value.replace(/[^0-9]/g, '')"
                                    >
                                </div>
                            </div>
                        </div>
                        <div class="intro-y col-span-12 md:col-span-12">
                            <div class="input mt-3">
                                <div>
                                    <label for="regular-form-1" class="form-label">System Intruction</label>
                                    <textarea type="text" name="system_intruction" id="system_intruction"
                                    class="form-control" placeholder="System Intruction" required>{!! @$aiAstro->system_intruction !!}</textarea>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div id="example-tab-3" class="tab-pane leading-relaxed" role="tabpanel" aria-labelledby="example-3-tab">
                        <div class="input mt-3">
                            <div>
                                <label for="regular-form-1" class="form-label">Welcome Message</label>
                                <textarea name="welcome_message" id="welcome_message" class="form-control">{!! @$aiAstro->welcome_message !!}</textarea>
                            </div>
                        </div>

                        <div class="intro-y grid grid-cols-12 gap-6 mt-3">
                            <div class="intro-y col-span-6 md:col-span-4">
                                <label for="tone" class="form-label">Tone</label>
                                <select name="tone" id="tone" class="form-control">
                                    @foreach (['Professional','Friendly','Traditional','Simple','Detailed'] as $opt)
                                    <option value="{{ $opt }}" @if(@$aiAstro->tone==$opt) selected @endif>{{ $opt }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="intro-y col-span-6 md:col-span-4">
                                <label for="response_style" class="form-label">Response Style</label>
                                <select name="response_style" id="response_style" class="form-control">
                                    @foreach (['Short','Balanced','Detailed'] as $opt)
                                    <option value="{{ $opt }}" @if(@$aiAstro->response_style==$opt) selected @endif>{{ $opt }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="intro-y col-span-6 md:col-span-4">
                                <label for="response_length" class="form-label">Response Length</label>
                                <select name="response_length" id="response_length" class="form-control">
                                    @foreach (['Short','Balanced','Detailed'] as $opt)
                                    <option value="{{ $opt }}" @if(@$aiAstro->response_length==$opt) selected @endif>{{ $opt }}</option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <div class="input mt-3">
                            <div>
                                <label for="astrology_provider" class="form-label">Astrology Data Provider</label>
                                <select name="astrology_provider" id="astrology_provider" class="form-control">
                                    <option value="vedic" @if(@$aiAstro->astrology_provider != 'astrologyapi') selected @endif>VedicAstroAPI</option>
                                    <option value="astrologyapi" @if(@$aiAstro->astrology_provider == 'astrologyapi') selected @endif>AstrologyAPI.com</option>
                                </select>
                                <small class="text-muted">Which astrology API this astrologer's answers are grounded in. Configure credentials under AI Astrologer &raquo; Vedic API Settings / AstrologyAPI Settings.</small>
                            </div>
                        </div>

                        <div class="input mt-3">
                            <div>
                                <label for="regular-form-1" class="form-label">Custom Instructions</label>
                                <textarea name="custom_instructions" id="custom_instructions" class="form-control">{!! @$aiAstro->custom_instructions !!}</textarea>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
</form>

@endsection
@section('script')

<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"  ></script>
<script type="text/javascript"></script>
<script>
    var spinner = $('.loader');
    $(window).on('load', function() {
        $('.loader').hide();
    });

    $(document).ready(function() {
        jQuery('.select2').select2({
            allowClear: true,
            tags: true,
            tokenSeparators: [',', ' ']
        });
    });

    function preview() {
        document.getElementById("thumb").style.display = "block";
        thumb.src = URL.createObjectURL(event.target.files[0]);
    }
</script>


<script>

    jQuery(function() {
        jQuery('#editaiastrologer').submit(function(e) {
            e.preventDefault();

            var form = document.getElementById('editaiastrologer');
            if (form.checkValidity() === false) {
                form.reportValidity();
                return;
            }

            spinner.show();

            jQuery('.input .text-danger').remove();

            var data = new FormData(this);
            var astrologerId = {{$aiAstro->id}};
            jQuery.ajax({
                type: 'POST',
                url: "{{ route('update.ai.astrologer', '') }}/" + astrologerId, // Append ID to the route
                data: data,
                dataType: 'JSON',
                processData: false,
                contentType: false,
                success: function(response) {
                    console.log(response);
                    toastr.success(response.success);
                    spinner.hide();
                    location.href = "{{route('ai.astrologers')}}";

                },

                error: function(xhr) {
                    spinner.hide();
                    console.log(xhr.responseJSON);

                    if (xhr.responseJSON.errors) {
                        var errors = xhr.responseJSON.errors;
                        var errorMessageDiv = jQuery('#error-message');
                        errorMessageDiv.html('').hide(); // Clear previous messages

                        for (var key in errors) {
                            if (errors.hasOwnProperty(key)) {
                                errorMessageDiv.append('<p>' + errors[key][0] + '</p>');
                            }
                        }
                        errorMessageDiv.show(); // Show the error message container
                    } else {
                        jQuery('#error-message').html('<p>An unexpected error occurred.</p>').show();
                    }
                }
            });
        });
    });
</script>
@endsection
