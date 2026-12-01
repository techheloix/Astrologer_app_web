<?php

namespace App\Http\Controllers\API\User;

use App\Http\Controllers\Controller;
use App\Models\AdminModel\ProductDetail;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ProductDetailController extends Controller
{

    //Get all astromall product details
    public function getProductDetails(Request $req)
    {
        try {
            if (!auth()->user()) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401],401);
            }
            $productDetails = ProductDetail::query();
            if ($s = $req->input(key: 's')) {
                $productDetails->whereRaw(sql: "question LIKE '%" . $s . "%' ");
            }

            return response()->json([
                'recordList' => $productDetails->get(),
                'status' => 200
            ],200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500
            ],500);
        }
    }

    //Add a new product detail (Q&A) for an astromall product
    public function addProductDetails(Request $req)
    {
        try {
            if (!auth()->user()) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }

            $data = $req->only('astromallProductId', 'question', 'answer');
            $validator = Validator::make($data, [
                'astromallProductId' => 'required|exists:astromall_products,id',
                'question' => 'required|string',
                'answer' => 'required|string',
            ]);

            if ($validator->fails()) {
                return response()->json(['error' => $validator->messages(), 'status' => 400], 400);
            }

            $productDetail = ProductDetail::create($data);

            return response()->json([
                'message' => 'Product detail added successfully',
                'productDetail' => $productDetail,
                'status' => 200,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }

    //Update an existing product detail
    public function updateProductDetails(Request $req, $id)
    {
        try {
            if (!auth()->user()) {
                return response()->json(['error' => 'Unauthorized', 'status' => 401], 401);
            }

            $productDetail = ProductDetail::find($id);
            if (!$productDetail) {
                return response()->json(['message' => 'Product detail not found', 'status' => 404], 404);
            }

            $productDetail->astromallProductId = $req->astromallProductId ?? $productDetail->astromallProductId;
            $productDetail->question = $req->question ?? $productDetail->question;
            $productDetail->answer = $req->answer ?? $productDetail->answer;
            $productDetail->update();

            return response()->json([
                'message' => 'Product detail updated successfully',
                'productDetail' => $productDetail,
                'status' => 200,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }

    //Active/InActive product detail
    public function activeProductDetails(Request $req, $id)
    {
        try {
            $productDetail = ProductDetail::find($id);
            if ($productDetail) {
                $productDetail->isActive = $req->isActive;
                $productDetail->update();
                return response()->json([
                    'message' => 'Product detail status changed successfully',
                    'productDetail' => $productDetail,
                    'status' => 200,
                ], 200);
            } else {
                return response()->json(['message' => 'Product detail not found', 'status' => 404], 404);
            }
        } catch (\Exception $e) {
            return response()->json([
                'error' => false,
                'message' => $e->getMessage(),
                'status' => 500,
            ], 500);
        }
    }
}
