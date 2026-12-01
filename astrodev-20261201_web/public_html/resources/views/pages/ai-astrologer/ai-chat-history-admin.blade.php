@extends('../layout/' . $layout)

@section('subhead')
<title>AI Chat History</title>
@endsection

@section('subcontent')
<div class="loader" style="display:none;"></div>
<h2 class="intro-y text-lg font-medium mt-10">AI Astrologer &raquo; AI Chat History</h2>

<div class="intro-y box p-5 mt-5">
    <form method="GET" class="grid grid-cols-12 gap-4 items-end">
        <div class="col-span-12 sm:col-span-3">
            <label class="form-label">Customer (name or id)</label>
            <input type="text" name="customer" class="form-control" value="{{ request('customer') }}">
        </div>
        <div class="col-span-12 sm:col-span-3">
            <label class="form-label">AI Astrologer</label>
            <select name="astrologerId" class="form-control">
                <option value="">All</option>
                @foreach ($astrologers as $a)
                <option value="{{ $a->id }}" @if(request('astrologerId') == $a->id) selected @endif>{{ $a->name }}</option>
                @endforeach
            </select>
        </div>
        <div class="col-span-6 sm:col-span-2">
            <label class="form-label">Status</label>
            <select name="status" class="form-control">
                <option value="">All</option>
                @foreach (['active','completed','failed'] as $s)
                <option value="{{ $s }}" @if(request('status') == $s) selected @endif>{{ ucfirst($s) }}</option>
                @endforeach
            </select>
        </div>
        <div class="col-span-3 sm:col-span-2">
            <label class="form-label">From</label>
            <input type="date" name="dateFrom" class="form-control" value="{{ request('dateFrom') }}">
        </div>
        <div class="col-span-3 sm:col-span-2">
            <label class="form-label">To</label>
            <input type="date" name="dateTo" class="form-control" value="{{ request('dateTo') }}">
        </div>
        <div class="col-span-12">
            <button type="submit" class="btn btn-primary shadow-md">Filter</button>
            <a href="{{ route('ai.astrologer.chat.history') }}" class="btn btn-outline-secondary shadow-md">Reset</a>
        </div>
    </form>
</div>

<div class="intro-y col-span-12 overflow-auto lg:overflow-visible list-table mt-5">
    <table class="table table-report" aria-label="ai-chat-history">
        <thead class="sticky-top">
            <tr>
                <th class="whitespace-nowrap">Customer</th>
                <th class="whitespace-nowrap">AI Astrologer</th>
                <th class="whitespace-nowrap">Last Message</th>
                <th class="text-center whitespace-nowrap">Messages</th>
                <th class="text-center whitespace-nowrap">Status</th>
                <th class="whitespace-nowrap">Started At</th>
                <th class="whitespace-nowrap">Last Activity</th>
                <th class="text-center whitespace-nowrap">Actions</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($conversations as $conv)
            <tr class="intro-x">
                <td>{{ $conv->customer_name ?? ('Customer #' . $conv->customer_id) }}</td>
                <td>{{ $conv->astrologer_name ?? ('Astrologer #' . $conv->ai_astrologer_id) }}</td>
                <td style="max-width:260px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{ $conv->last_message }}</td>
                <td class="text-center">{{ $conv->messages_count }}</td>
                <td class="text-center">
                    <span class="badge {{ $conv->status === 'completed' ? 'bg-success' : ($conv->status === 'failed' ? 'bg-danger' : 'bg-warning') }}">
                        {{ ucfirst($conv->status) }}
                    </span>
                </td>
                <td>{{ $conv->started_at }}</td>
                <td>{{ $conv->updated_at }}</td>
                <td class="text-center">
                    <a href="{{ route('ai.astrologer.chat.history.show', $conv->id) }}">View</a>
                </td>
            </tr>
            @empty
            <tr><td colspan="8" class="text-center">No conversations found.</td></tr>
            @endforelse
        </tbody>
    </table>
</div>

<div class="mt-3">
    {{ $conversations->links() }}
</div>
@endsection
