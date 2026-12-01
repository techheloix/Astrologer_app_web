<?php

namespace App\Http\Controllers\API\Astrologer;

use App\Http\Controllers\Controller;
use App\Models\AstrologerModel\AstrologerProduct;
use Illuminate\Http\Request;

class AstrologerProductController extends Controller
{
    //Get astrologers offering the given product
    public function getAstrologerForProduct(Request $req)
    {
        try {
            $astrologerProduct = AstrologerProduct::query()
                ->join('astrologers', 'astrologers.id', '=', 'astrologer_product.astrologerId')
                ->where('astrologer_product.isActive', 1)
                ->where('astrologer_product.isDelete', 0);

            if ($req->productId) {
                $astrologerProduct->where('astrologer_product.productId', $req->productId);
            }

            $recordCount = $astrologerProduct->count();
            $astrologerProduct->select('astrologer_product.*', 'astrologers.name as astrologerName', 'astrologers.profileImage')
                ->orderBy('astrologer_product.id', 'DESC');

            if ($req->startIndex >= 0 && $req->fetchRecord) {
                $astrologerProduct->skip($req->startIndex);
                $astrologerProduct->take($req->fetchRecord);
            }

            return response()->json([
                'recordList' => $astrologerProduct->get(),
                'status' => 200,
                'totalRecords' => $recordCount,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }
}
