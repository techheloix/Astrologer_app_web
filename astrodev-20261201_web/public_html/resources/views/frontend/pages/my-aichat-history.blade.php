@extends('frontend.layout.master')
<style>
    .aichat-wrap { max-height: 65vh; overflow-y: auto; padding: 16px; border: 1px solid rgba(255,255,255,.15); border-radius: 10px; }
    .aichat-row { display: flex; margin-bottom: 12px; }
    .aichat-row.me { justify-content: flex-end; }
    .aichat-bubble { max-width: 75%; padding: 10px 14px; border-radius: 14px; white-space: pre-wrap; word-break: break-word; }
    .aichat-row.me .aichat-bubble { background: #bff0c4; color: #111; border-bottom-right-radius: 4px; }
    .aichat-row.ai .aichat-bubble { background: #2b2b2b; color: #fff; border-bottom-left-radius: 4px; }
    .aichat-time { font-size: 11px; opacity: .65; margin-top: 4px; }
</style>
@section('content')
    <div class="container py-4">
        <a href="{{ route('front.getMyAiChat') }}" style="color:inherit;text-decoration:none">
            <i class="fa fa-chevron-left"></i> My Ai Chats
        </a>
        <h1 class="h3 font-weight-bold mt-3">Chat with {{ $history->astrologerName }}</h1>
        <p class="text-muted">
            {{ date('d-m-Y h:i a', strtotime($history->created_at)) }} &middot; {{ ceil($history->chat_duration / 60) }} minutes
        </p>

        <div class="aichat-wrap">
            @forelse ($messages as $m)
                <div class="aichat-row {{ $m->sender_type === 'customer' ? 'me' : 'ai' }}">
                    <div>
                        <div class="aichat-bubble">{{ $m->message }}</div>
                        <div class="aichat-time {{ $m->sender_type === 'customer' ? 'text-right' : '' }}">
                            {{ date('d-m-Y h:i a', strtotime($m->created_at)) }}
                        </div>
                    </div>
                </div>
            @empty
                <p class="text-muted mb-0">No messages were exchanged in this chat.</p>
            @endforelse
        </div>
    </div>
@endsection
