//
//  ScanViewController.swift
//  Project-QRCode
//
//  Created by Amit Bhujbal on 25/02/2026.
//

import UIKit
import AVFoundation

class ScanViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var scanCameraButton: UIButton!
    @IBOutlet weak var warningView: UIView!
    @IBOutlet weak var warningLabel: UILabel!
    
    var captureSession: AVCaptureSession!
    var previewLayer: AVCaptureVideoPreviewLayer!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        textView.layer.cornerRadius = 10
        textView.clipsToBounds = true
        textView.layer.cornerRadius = 5
        textView.layer.borderColor = UIColor.gray.withAlphaComponent(0.5).cgColor
        textView.layer.borderWidth = 0.5
        
        warningView.isHidden = true
        warningView.layer.cornerRadius = 10
        
        setupQRCodeScanner()
    }
    
    @IBAction func dismissButton(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    //MARK: Camera Scanner - QR Code Image
    func setupQRCodeScanner() {
        captureSession = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            print("WARNING - No video camera is available.")
            warningLabel.text = "No video camera is available."
            warningView.isHidden = false
            scanCameraButton.isEnabled = false
            return
        }
        
        guard let videoInput = try? AVCaptureDeviceInput(device: videoCaptureDevice) else {
            print("Failed to create video input.")
            warningLabel.text = "Failed to create video input."
            warningView.isHidden = false
            scanCameraButton.isHidden = false
            return
        }
        
        captureSession.addInput(videoInput)
        
        let metadataOutput = AVCaptureMetadataOutput()
        captureSession.addOutput(metadataOutput)
        
        metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
        metadataOutput.metadataObjectTypes = [.qr]
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        view.layer.addSublayer(previewLayer)
        
        captureSession.startRunning()
    }
    
    //MARK: Banner Warning
    @IBAction func warningDismissButton(_ sender: Any) {
        warningView.isHidden = true
    }
    
    //MARK: Select Photo Library
    @IBAction func openPhotoLibrary(_ sender: UIButton) {
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = .photoLibrary
        imagePicker.delegate = self
        present(imagePicker, animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            if let ciImage = CIImage(image: image) {
                detectQRCode(from: ciImage)
            }
        }
        picker.dismiss(animated: true, completion: nil)
    }
    
    //MARK: Detect OR Code to Text
    func detectQRCode(from ciImage: CIImage) {
        let context = CIContext()
        if let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: context, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]) {
            let features = detector.features(in: ciImage)
            if let firstFeature = features.first as? CIQRCodeFeature, let decodedText = firstFeature.messageString {
                textView.text = decodedText
            }
        }
    }
    
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject {
            if let text = metadataObject.stringValue {
                captureSession.stopRunning()
                textView.text = text
            }
        }
    }
    
    //MARK: Scan Button
    @IBAction func startScanning(_ sender: UIButton) {
        if !captureSession.isRunning {
            captureSession.startRunning()
        }
    }
}
