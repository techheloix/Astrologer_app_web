<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Additive only: adds the paid-session layer on top of the existing
 * ai_conversations / ai_messages / ai_chat_histories tables, which are NOT
 * altered. Conversation = long-lived context; ai_chat_sessions = one paid
 * time period (a conversation can have many sessions).
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('ai_chat_sessions')) {
            Schema::create('ai_chat_sessions', function (Blueprint $table) {
                $table->bigIncrements('id');
                $table->char('session_token', 36)->unique();
                $table->bigInteger('customer_id')->index();
                $table->bigInteger('ai_astrologer_id')->index();
                $table->bigInteger('conversation_id')->nullable()->index();
                // 'new' | 'continue' | 'legacy' (legacy = settled from an old client that never started a session)
                $table->string('mode', 10)->default('new');
                // Configured chat_charge at the moment the session was created (INR) and the
                // effective per-minute rate in the customer's wallet currency.
                $table->decimal('configured_rate', 12, 4)->default(0);
                $table->decimal('rate_per_minute', 12, 4)->default(0);
                $table->integer('inr_usd_conversion_rate')->default(1);
                $table->integer('selected_duration')->default(0);          // seconds
                $table->decimal('total_amount', 12, 4)->default(0);        // rate x selected minutes (max session value)
                $table->decimal('amount_charged', 12, 4)->default(0);      // actually billed at settlement
                $table->integer('billed_seconds')->default(0);
                $table->boolean('is_free')->default(false);
                $table->string('status', 12)->default('active');           // active | completed
                $table->string('billing_status', 10)->default('pending');  // pending | billed
                // Non-null only while active: UNIQUE => one active session per customer+astrologer,
                // which is what stops double clicks / multiple tabs / retries creating a second one.
                $table->string('active_lock', 64)->nullable()->unique();
                $table->timestamp('started_at')->nullable();
                $table->timestamp('validated_till')->nullable();
                $table->timestamp('ended_at')->nullable();
                $table->timestamp('billed_at')->nullable();
                $table->bigInteger('order_id')->nullable();
                $table->bigInteger('ai_chat_history_id')->nullable();
                $table->timestamps();
                $table->index(['customer_id', 'ai_astrologer_id', 'status'], 'ai_chat_sessions_cust_astro_status');
            });
        }

        // Rolling summary of a conversation so long conversations don't need their whole
        // history replayed to the AI. Separate table so ai_conversations stays untouched.
        if (!Schema::hasTable('ai_conversation_summaries')) {
            Schema::create('ai_conversation_summaries', function (Blueprint $table) {
                $table->bigIncrements('id');
                $table->bigInteger('conversation_id')->unique();
                $table->mediumText('summary');
                $table->bigInteger('last_message_id')->default(0);
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('ai_conversation_summaries');
        Schema::dropIfExists('ai_chat_sessions');
    }
};
