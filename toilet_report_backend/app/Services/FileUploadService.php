<?php

namespace App\Services;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class FileUploadService
{
    /**
     * Upload and compress an image file.
     *
     * @param UploadedFile $file
     * @param string $folder Directory path relative to storage/app/public/
     * @param int $maxWidth Max width for resizing
     * @return string Path to the stored file, relative to storage/app/public/
     */
    public function uploadImage(UploadedFile $file, string $folder, int $maxWidth = 1920): string
    {
        $extension = strtolower($file->getClientOriginalExtension());
        $fileName = Str::uuid() . '.' . $extension;
        $tempPath = $file->getRealPath();

        // Check if GD extension is available and file is an image
        if (extension_loaded('gd') && in_array($extension, ['jpg', 'jpeg', 'png', 'webp', 'gif'])) {
            $imageInfo = @getimagesize($tempPath);
            if ($imageInfo) {
                $width = $imageInfo[0];
                $height = $imageInfo[1];

                if ($width > $maxWidth) {
                    $newWidth = $maxWidth;
                    $newHeight = (int) (($height / $width) * $maxWidth);

                    $srcImage = null;
                    switch ($extension) {
                        case 'jpg':
                        case 'jpeg':
                            $srcImage = @imagecreatefromjpeg($tempPath);
                            break;
                        case 'png':
                            $srcImage = @imagecreatefrompng($tempPath);
                            break;
                        case 'webp':
                            $srcImage = @imagecreatefromwebp($tempPath);
                            break;
                        case 'gif':
                            $srcImage = @imagecreatefromgif($tempPath);
                            break;
                    }

                    if ($srcImage) {
                        $dstImage = imagecreatetruecolor($newWidth, $newHeight);

                        // Preserve transparency
                        if (in_array($extension, ['png', 'gif'])) {
                            imagealphablending($dstImage, false);
                            imagesavealpha($dstImage, true);
                            $transparent = imagecolorallocatealpha($dstImage, 255, 255, 255, 127);
                            imagefilledrectangle($dstImage, 0, 0, $newWidth, $newHeight, $transparent);
                        }

                        imagecopyresampled($dstImage, $srcImage, 0, 0, 0, 0, $newWidth, $newHeight, $width, $height);

                        $tempCompressed = tempnam(sys_get_temp_dir(), 'img_');
                        switch ($extension) {
                            case 'jpg':
                            case 'jpeg':
                                imagejpeg($dstImage, $tempCompressed, 85);
                                break;
                            case 'png':
                                imagepng($dstImage, $tempCompressed, 6);
                                break;
                            case 'webp':
                                imagewebp($dstImage, $tempCompressed, 80);
                                break;
                            case 'gif':
                                imagegif($dstImage, $tempCompressed);
                                break;
                        }

                        $path = Storage::disk('public')->putFileAs($folder, new \Illuminate\Http\File($tempCompressed), $fileName);

                        imagedestroy($srcImage);
                        imagedestroy($dstImage);
                        @unlink($tempCompressed);

                        return $path;
                    }
                }
            }
        }

        // Fallback: standard upload if GD is not loaded, size is smaller, or parsing fails
        return $file->storeAs($folder, $fileName, 'public');
    }
}
