@extends('../layout/' . $layout)

@section('subhead')
<title>Conversation Detail</title>
@endsection

@section('subcontent')
<h2 class="intro-y text-lg font-medium mt-10">AI Astrologer &raquo; Conversation Detail</h2>
<a href="{{ route('ai.astrologer.chat.history') }}" class="mt-2 d-inline-block">&larr; Back to AI Chat History</a>

<div class="intro-y box p-5 mt-5">
    <div class="grid grid-cols-12 gap-4">
        <div class="col-span-12 sm:col-span-6">
            <strong>Customer:</strong> {{ $conversation->customer_name ?? ('Customer #' . $conversation->customer_id) }}
            @if($conversation->customer_email) ({{ $conversation->customer_email }}) @endif
        </div>
        <div class="col-span-12 sm:col-span-6">
            <strong>AI Astrologer:</strong> {{ $conversation->astrologer_name ?? ('Astrologer #' . $conversation->ai_astrologer_id) }}
        </div>
        <div class="col-span-6 sm:col-span-3">
            <strong>Status:</strong> {{ ucfirst($conversation->status) }}
        </div>
        <div class="col-span-6 sm:col-span-3">
            <strong>Messages:</strong> {{ $messages->count() }}
        </div>
        <div class="col-span-6 sm:col-span-3">
            <strong>Started:</strong> {{ $conversation->started_at }}
        </div>
        <div class="col-span-6 sm:col-span-3">
            <strong>Ended:</strong> {{ $conversation->ended_at ?? '-' }}
        </div>
    </div>
</div>

<div class="intro-y box p-5 mt-5" style="max-height:600px;overflow-y:auto;">
    @forelse ($messages as $m)
    <div class="mb-3 p-3" style="border-radius:8px; background: {{ $m->sender_type === 'ai' ? '#e9ecef' : '#d7ecff' }};">
        <div class="font-medium">
            {{ $m->sender_type === 'ai' ? 'AI' : 'Customer' }}
            @if($m->status === 'failed') <span class="badge bg-danger">failed</span> @endif
            <span class="text-muted" style="font-size:12px;float:right;">{{ $m->created_at }}</span>
        </div>
        <div>{{ $m->message }}</div>
    </div>
    @empty
    <p class="text-center">No messages in this conversation.</p>
    @endforelse
</div>
@endsection
