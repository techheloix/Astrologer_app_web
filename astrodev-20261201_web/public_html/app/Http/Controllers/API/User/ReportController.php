<?php

namespace App\Http\Controllers\API\User;

use App\Http\Controllers\Controller;
use App\Models\UserModel\CallRequest;
use App\Models\UserModel\ChatRequest;
use App\Models\UserModel\UserOrder;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * JSON versions of the admin panel reports (call/chat history, earnings, orders).
 * These expose customer/astrologer data, so every method requires an admin session.
 */
class ReportController extends Controller
{
    protected int $limit = 15;

    protected function unauthorized()
    {
        return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
    }

    protected function paged($items, int $total, int $page)
    {
        return [
            'recordList' => $items,
            'totalRecords' => $total,
            'totalPages' => (int) ceil($total / $this->limit),
            'page' => $page,
            'status' => 200,
        ];
    }

    protected function applyDateFilter($query, Request $req, string $column)
    {
        $from = $req->from_date;
        $to = $req->to_date;

        if ($from && $to) {
            $query->whereBetween($column, [$from . ' 00:00:00', $to . ' 23:59:59']);
        } elseif ($from) {
            $query->where($column, '>=', $from . ' 00:00:00');
        } elseif ($to) {
            $query->where($column, '<=', $to . ' 23:59:59');
        }

        return $query;
    }

    protected function error(\Exception $e)
    {
        return response()->json(['error' => false, 'message' => $e->getMessage(), 'status' => 500], 500);
    }

    public function getCallHistory(Request $req)
    {
        try {
            if (!Auth::guard('web')->check()) {
                return $this->unauthorized();
            }

            $page = max(1, (int) $req->page);
            $call = CallRequest::join('astrologers as astr', 'astr.id', '=', 'callrequest.astrologerId')
                ->join('users as u', 'u.id', '=', 'callrequest.userId')
                ->select('u.name as userName', 'astr.name as astrologerName', 'callrequest.*')
                ->orderBy('callrequest.id', 'DESC');

            if ($s = $req->searchString) {
                $call->where(function ($q) use ($s) {
                    $q->where('u.name', 'LIKE', '%' . $s . '%')
                        ->orWhere('u.contactNo', 'LIKE', '%' . $s . '%')
                        ->orWhere('astr.name', 'LIKE', '%' . $s . '%')
                        ->orWhere('astr.contactNo', 'LIKE', '%' . $s . '%');
                });
            }
            $this->applyDateFilter($call, $req, 'callrequest.created_at');

            $total = $call->count();
            $rows = $call->skip(($page - 1) * $this->limit)->take($this->limit)->get();

            return response()->json($this->paged($rows, $total, $page), 200);
        } catch (\Exception $e) {
            return $this->error($e);
        }
    }

    public function getChatHistory(Request $req)
    {
        try {
            if (!Auth::guard('web')->check()) {
                return $this->unauthorized();
            }

            $page = max(1, (int) $req->page);
            $chat = ChatRequest::join('astrologers as astro', 'astro.id', '=', 'chatrequest.astrologerId')
                ->join('users as ur', 'ur.id', '=', 'chatrequest.userId')
                ->select('ur.name as userName', 'ur.contactNo as contactNo', 'astro.name as astrologerName', 'chatrequest.*')
                ->orderBy('chatrequest.id', 'DESC');

            if ($s = $req->searchString) {
                $chat->where(function ($q) use ($s) {
                    $q->where('ur.name', 'LIKE', '%' . $s . '%')
                        ->orWhere('ur.contactNo', 'LIKE', '%' . $s . '%')
                        ->orWhere('astro.name', 'LIKE', '%' . $s . '%')
                        ->orWhere('astro.contactNo', 'LIKE', '%' . $s . '%');
                });
            }
            $this->applyDateFilter($chat, $req, 'chatrequest.created_at');

            $total = $chat->count();
            $rows = $chat->skip(($page - 1) * $this->limit)->take($this->limit)->get();

            return response()->json($this->paged($rows, $total, $page), 200);
        } catch (\Exception $e) {
            return $this->error($e);
        }
    }

    // Admin commission earned per astrologer, split by commission type
    // (1 chat, 2 call, 3 report, 5 gift, 6 puja, 8 course).
    public function partnerWiseEarning(Request $req)
    {
        try {
            if (!Auth::guard('web')->check()) {
                return $this->unauthorized();
            }

            $page = max(1, (int) $req->page);

            $query = DB::table('admin_get_commissions as c')
                ->join('order_request as o', 'o.id', '=', 'c.orderId')
                ->join('astrologers as a', 'a.id', '=', 'o.astrologerId')
                ->whereNotNull('o.astrologerId')
                ->selectRaw('o.astrologerId, a.name as astrologerName, SUM(c.amount) as totalEarning,
                    SUM(CASE WHEN c.commissionTypeId = 1 THEN c.amount ELSE 0 END) as chatEarning,
                    SUM(CASE WHEN c.commissionTypeId = 2 THEN c.amount ELSE 0 END) as callEarning,
                    SUM(CASE WHEN c.commissionTypeId = 3 THEN c.amount ELSE 0 END) as reportEarning,
                    SUM(CASE WHEN c.commissionTypeId = 5 THEN c.amount ELSE 0 END) as giftEarning,
                    SUM(CASE WHEN c.commissionTypeId = 6 THEN c.amount ELSE 0 END) as pujaEarning,
                    SUM(CASE WHEN c.commissionTypeId = 8 THEN c.amount ELSE 0 END) as courseEarning')
                ->groupBy('o.astrologerId', 'a.name');

            if ($req->astrologerId) {
                $query->where('o.astrologerId', $req->astrologerId);
            }

            $all = $query->get();
            $aiChatEarning = UserOrder::where('orderType', 'aiChat')->sum('totalPayable');
            foreach ($all as $row) {
                $row->aichatearning = $aiChatEarning;
            }

            $rows = $all->slice(($page - 1) * $this->limit, $this->limit)->values();

            return response()->json($this->paged($rows, $all->count(), $page), 200);
        } catch (\Exception $e) {
            return $this->error($e);
        }
    }

    // Orders (non-astromall) earned by one astrologer. Requires `id` = astrologerId.
    public function getAstrologerEarning(Request $req)
    {
        try {
            if (!Auth::guard('web')->check()) {
                return $this->unauthorized();
            }
            if (!$req->id) {
                return response()->json(['message' => 'id (astrologerId) is required', 'status' => 400], 400);
            }

            $page = max(1, (int) $req->page);
            $earning = UserOrder::join('users as us', 'us.id', '=', 'order_request.userId')
                ->where('order_request.astrologerId', '=', $req->id)
                ->where('order_request.orderType', '!=', 'astromall')
                ->select('us.name as userName', 'order_request.*')
                ->orderBy('order_request.id', 'DESC');

            if ($s = $req->searchString) {
                $earning->where('us.name', 'LIKE', '%' . $s . '%');
            }
            if ($req->orderType) {
                $earning->where('order_request.orderType', $req->orderType);
            }
            $this->applyDateFilter($earning, $req, 'order_request.created_at');

            $total = $earning->count();
            $rows = $earning->skip(($page - 1) * $this->limit)->take($this->limit)->get();

            $astrologerName = DB::table('astrologers')->where('id', $req->id)->value('name');
            foreach ($rows as $row) {
                $row->astrologerName = $astrologerName;
                $row->charge = $row->totalMin > 0 ? $row->totalPayable / $row->totalMin : 0;
            }

            $response = $this->paged($rows, $total, $page);
            $response['currency'] = DB::table('systemflag')->where('name', 'currencySymbol')->value('value');

            return response()->json($response, 200);
        } catch (\Exception $e) {
            return $this->error($e);
        }
    }

    // Astromall (shop) orders with product, category and delivery address.
    public function orderRequest(Request $req)
    {
        try {
            if (!Auth::guard('web')->check()) {
                return $this->unauthorized();
            }

            $page = max(1, (int) $req->page);
            $orders = UserOrder::join('astromall_products as astromall', 'astromall.id', '=', 'order_request.productId')
                ->join('product_categories as category', 'category.id', '=', 'astromall.productCategoryId')
                ->join('users as us', 'us.id', '=', 'order_request.userId')
                ->leftJoin('order_addresses as address', 'address.id', '=', 'order_request.orderAddressId')
                ->where('order_request.orderType', '=', 'astromall')
                ->select('order_request.*', 'us.name as userName', 'us.contactNo as userContactNo', 'astromall.name as productName',
                    'category.name as categoryName', 'astromall.productImage', 'address.name as addressUserName',
                    'address.phoneNumber', 'address.phoneNumber2', 'address.flatNo', 'address.locality', 'address.landmark',
                    'address.city', 'address.state', 'address.country', 'address.pincode')
                ->orderBy('order_request.id', 'DESC');

            if ($s = $req->searchString) {
                $orders->where(function ($q) use ($s) {
                    $q->where('us.name', 'LIKE', '%' . $s . '%')
                        ->orWhere('us.contactNo', 'LIKE', '%' . $s . '%');
                });
            }

            $total = $orders->count();
            $rows = $orders->skip(($page - 1) * $this->limit)->take($this->limit)->get();

            // Same GST figure the admin "Order Request" page shows.
            foreach ($rows as $row) {
                $row->gstAmount = $row->gstPercent > 0 ? number_format($row->payableAmount / $row->gstPercent, 2, '.', ',') : 0;
            }

            return response()->json($this->paged($rows, $total, $page), 200);
        } catch (\Exception $e) {
            return $this->error($e);
        }
    }
}
