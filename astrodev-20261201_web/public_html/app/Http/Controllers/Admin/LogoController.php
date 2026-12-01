<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Validator;

class LogoController extends Controller
{
    // Every logo in the site (admin panel, website, astrologer panel, PDFs,
    // emails, favicon) reads this single systemflag row.
    private const FLAG = 'AdminLogo';

    public function index()
    {
        if (!Auth::guard('web')->check()) {
            return redirect('/admin/login');
        }

        $logo = DB::table('systemflag')->where('name', self::FLAG)->value('value');

        return view('pages.logo-settings', compact('logo'));
    }

    public function update(Request $req)
    {
        if (!Auth::guard('web')->check()) {
            return response()->json(['error' => ['logo' => ['Please login again.']]], 401);
        }

        $validator = Validator::make($req->all(), [
            'logo' => 'required|file|mimes:png,jpg,jpeg,webp,gif,svg|max:2048',
        ], [
            'logo.required' => 'Please choose a logo image.',
            'logo.mimes' => 'Logo must be a png, jpg, jpeg, webp, gif or svg image.',
            'logo.max' => 'Logo must be smaller than 2 MB.',
        ]);
        if ($validator->fails()) {
            return response()->json(['error' => $validator->getMessageBag()->toArray()]);
        }

        try {
            $file = $req->file('logo');
            $dir = public_path('storage/images/');
            if (!is_dir($dir) && !mkdir($dir, 0755, true) && !is_dir($dir)) {
                throw new \RuntimeException('Failed to create directory: ' . $dir);
            }

            // New file name on every upload so browsers/CDNs never serve the old logo.
            $fileName = self::FLAG . Carbon::now()->timestamp . '.' . strtolower($file->getClientOriginalExtension());
            $file->move($dir, $fileName);
            $newPath = 'public/storage/images/' . $fileName;

            $old = DB::table('systemflag')->where('name', self::FLAG)->value('value');
            DB::table('systemflag')->where('name', self::FLAG)->update(['value' => $newPath]);

            // Only remove the previous upload, never an arbitrary path.
            if ($old && $old !== $newPath && str_starts_with(basename($old), self::FLAG) && File::exists(public_path($old))) {
                File::delete(public_path($old));
            }

            return response()->json(['success' => 'Logo updated successfully', 'logo' => '/' . $newPath]);
        } catch (\Exception $e) {
            return response()->json(['error' => ['logo' => [$e->getMessage()]]], 500);
        }
    }
}
