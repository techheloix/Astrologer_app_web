@extends('../layout/' . $layout)

@section('subhead')
<title>AI Reports</title>
@endsection

<style>
    .stat-card {
        background: #fff;
        border-radius: 10px;
        box-shadow: 0 2px 5px rgba(0,0,0,0.08);
        padding: 15px;
        text-align: center;
    }
    .stat-card .stat-value { font-size: 22px; font-weight: 600; }
    .stat-card .stat-label { font-size: 12px; color: #888; }
</style>

@section('subcontent')
<h2 class="intro-y text-lg font-medium mt-10">AI Astrologer &raquo; AI Reports ({{ $rangeLabel }})</h2>

<div class="intro-y box p-5 mt-5">
    <form method="GET" class="grid grid-cols-12 gap-4 items-end">
        <div class="col-span-12 sm:col-span-3">
            <label class="form-label">Date Range</label>
            <select name="range" class="form-control" onchange="this.form.submit()">
                <option value="today" @if(request('range')=='today') selected @endif>Today</option>
                <option value="yesterday" @if(request('range')=='yesterday') selected @endif>Yesterday</option>
                <option value="last_7_days" @if(request('range')=='last_7_days') selected @endif>Last 7 Days</option>
                <option value="last_30_days" @if(request('range','last_30_days')=='last_30_days') selected @endif>Last 30 Days</option>
                <option value="this_month" @if(request('range')=='this_month') selected @endif>This Month</option>
                <option value="custom" @if(request('range')=='custom') selected @endif>Custom Range</option>
            </select>
        </div>
        <div class="col-span-6 sm:col-span-3">
            <label class="form-label">From</label>
            <input type="date" name="dateFrom" class="form-control" value="{{ request('dateFrom') }}">
        </div>
        <div class="col-span-6 sm:col-span-3">
            <label class="form-label">To</label>
            <input type="date" name="dateTo" class="form-control" value="{{ request('dateTo') }}">
        </div>
        <div class="col-span-12 sm:col-span-3">
            <button type="submit" class="btn btn-primary shadow-md">Apply</button>
        </div>
    </form>
</div>

<div class="grid grid-cols-2 md:grid-cols-4 gap-4 mt-5">
    <div class="stat-card"><div class="stat-value">{{ $stats['total_astrologers'] }}</div><div class="stat-label">Total AI Astrologers</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['active_astrologers'] }}</div><div class="stat-label">Active AI Astrologers</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['total_conversations'] }}</div><div class="stat-label">Total Conversations</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['total_messages'] }}</div><div class="stat-label">Total Messages</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['unique_customers'] }}</div><div class="stat-label">Unique Customers</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['successful_ai_requests'] }}</div><div class="stat-label">Successful AI Requests</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['failed_ai_requests'] }}</div><div class="stat-label">Failed AI Requests</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['ai_api_requests'] }}</div><div class="stat-label">AI API Requests</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['total_vedic_requests'] }}</div><div class="stat-label">Total Vedic API Requests</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['successful_vedic_requests'] }}</div><div class="stat-label">Successful Vedic API Requests</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['failed_vedic_requests'] }}</div><div class="stat-label">Failed Vedic API Requests</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['total_input_tokens'] }}</div><div class="stat-label">Total Input Tokens</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['total_output_tokens'] }}</div><div class="stat-label">Total Output Tokens</div></div>
    <div class="stat-card"><div class="stat-value">{{ $stats['total_tokens'] }}</div><div class="stat-label">Total Tokens</div></div>
    <div class="stat-card"><div class="stat-value">{{ number_format($stats['revenue'], 2) }}</div><div class="stat-label">AI Consultation Revenue*</div></div>
</div>
<p class="text-muted mt-2" style="font-size:12px;">*Sum of ai_chat_histories.deduction (raw stored units; India/international rows may mix INR/USD, matching the existing billing records this figure is drawn from).</p>

<h3 class="intro-y text-md font-medium mt-8">AI Astrologer Usage</h3>
<div class="intro-y col-span-12 overflow-auto lg:overflow-visible list-table mt-2">
    <table class="table table-report">
        <thead><tr>
            <th>AI Astrologer</th><th class="text-center">Conversations</th><th class="text-center">Messages</th>
            <th class="text-center">Customers</th><th class="text-center">Successful</th><th class="text-center">Failed</th><th class="text-center">Revenue</th>
        </tr></thead>
        <tbody>
            @forelse ($astrologerReport as $row)
            <tr>
                <td>{{ $row->astrologer_name }}</td>
                <td class="text-center">{{ $row->conversations }}</td>
                <td class="text-center">{{ $row->messages }}</td>
                <td class="text-center">{{ $row->customers }}</td>
                <td class="text-center">{{ $row->successful_requests }}</td>
                <td class="text-center">{{ $row->failed_requests }}</td>
                <td class="text-center">{{ number_format($row->revenue, 2) }}</td>
            </tr>
            @empty
            <tr><td colspan="7" class="text-center">No data for this range.</td></tr>
            @endforelse
        </tbody>
    </table>
</div>

<h3 class="intro-y text-md font-medium mt-8">Customer Usage (top 100 by recent activity)</h3>
<div class="intro-y col-span-12 overflow-auto lg:overflow-visible list-table mt-2">
    <table class="table table-report">
        <thead><tr>
            <th>Customer</th><th class="text-center">Conversations</th><th class="text-center">Messages</th>
            <th class="text-center">Total Amount</th><th>Last Conversation</th><th>AI Astrologer Used</th>
        </tr></thead>
        <tbody>
            @forelse ($customerReport as $row)
            <tr>
                <td>{{ $row->customer_name }}</td>
                <td class="text-center">{{ $row->conversations }}</td>
                <td class="text-center">{{ $row->messages }}</td>
                <td class="text-center">{{ number_format($row->total_amount, 2) }}</td>
                <td>{{ $row->last_conversation }}</td>
                <td>{{ $row->astrologer_used }}</td>
            </tr>
            @empty
            <tr><td colspan="6" class="text-center">No data for this range.</td></tr>
            @endforelse
        </tbody>
    </table>
</div>

<h3 class="intro-y text-md font-medium mt-8">AI Provider Usage</h3>
<div class="intro-y col-span-12 overflow-auto lg:overflow-visible list-table mt-2">
    <table class="table table-report">
        <thead><tr>
            <th>Provider</th><th>Model</th><th class="text-center">Requests</th><th class="text-center">Successful</th>
            <th class="text-center">Failed</th><th class="text-center">Input Tokens</th><th class="text-center">Output Tokens</th><th class="text-center">Total Tokens</th>
        </tr></thead>
        <tbody>
            @forelse ($providerUsage as $row)
            <tr>
                <td>{{ $row->provider }}</td>
                <td>{{ $row->model }}</td>
                <td class="text-center">{{ $row->requests }}</td>
                <td class="text-center">{{ $row->successful_requests }}</td>
                <td class="text-center">{{ $row->failed_requests }}</td>
                <td class="text-center">{{ $row->input_tokens }}</td>
                <td class="text-center">{{ $row->output_tokens }}</td>
                <td class="text-center">{{ $row->total_tokens }}</td>
            </tr>
            @empty
            <tr><td colspan="8" class="text-center">No data for this range.</td></tr>
            @endforelse
        </tbody>
    </table>
</div>

<h3 class="intro-y text-md font-medium mt-8">Vedic API Usage</h3>
<div class="intro-y col-span-12 overflow-auto lg:overflow-visible list-table mt-2">
    <table class="table table-report">
        <thead><tr>
            <th>Endpoint</th><th class="text-center">Requests</th><th class="text-center">Success</th>
            <th class="text-center">Failure</th><th class="text-center">Avg Response Time</th>
        </tr></thead>
        <tbody>
            @forelse ($vedicUsage as $row)
            <tr>
                <td>{{ $row->endpoint }}</td>
                <td class="text-center">{{ $row->requests }}</td>
                <td class="text-center">{{ $row->success_count }}</td>
                <td class="text-center">{{ $row->failure_count }}</td>
                <td class="text-center">{{ $row->avg_response_time_ms ? round($row->avg_response_time_ms) . ' ms' : 'N/A' }}</td>
            </tr>
            @empty
            <tr><td colspan="5" class="text-center">No data for this range.</td></tr>
            @endforelse
        </tbody>
    </table>
</div>
@endsection
