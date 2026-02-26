//
//  ViewController.swift
//  Project-QRCode
//
//  Created by Amit Bhujbal on 25/02/2026.
//

import UIKit
import CoreImage

class ViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var qrCodeImageView: UIImageView!
    @IBOutlet weak var inputTextField: UITextField!
    @IBOutlet weak var generateButton: UIButton!
    @IBOutlet weak var exportButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        qrCodeImageView.layer.cornerRadius = 10
        qrCodeImageView.clipsToBounds = true
        qrCodeImageView.layer.borderWidth = 1
        qrCodeImageView.layer.borderColor = UIColor.lightGray.cgColor

        exportButton.isEnabled = false
        
        inputTextField.delegate = self
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            view.addGestureRecognizer(tap)
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return true
        }
    
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    //MARK: Generate OR Code Button
    @IBAction func generateQRCodeButtonTapped(_ sender: UIButton) {
        if let text = inputTextField.text, !text.isEmpty, let qrcodeImage = generateQRCode(from: text, size: CGSize(width: 250, height: 250)) {
            qrCodeImageView.image = qrcodeImage
            exportButton.isEnabled = true
        } else {
            qrCodeImageView.image = nil
            exportButton.isEnabled = false
        }
    }
    
    //MARK: Generate Create QR Code
    func generateQRCode(from string: String, size: CGSize) -> UIImage? {
        
        let data = string.data(using: .utf8)
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else {
            return nil
        }
        filter.setValue(data, forKey: "inputMessage")
        guard let outputImage = filter.outputImage else {
            return nil
        }
        
        let context = CIContext()
        let cgImage = context.createCGImage(outputImage, from: outputImage.extent)
        
        let scale = UIScreen.main.scale
        let resizedImage = UIImage(cgImage: cgImage!, scale: scale, orientation: .up)
        
        return resizedImage
    }
    
    //MARK: Export OR Code Button
    @IBAction func exportQRCodeButtonTapped() {
        if let qrCodeImage = qrCodeImageView.image {
            saveImageToPhotoLibrary(image: qrCodeImage)
        }
    }
    
    //MARK: Save to Photo Library
    func saveImageToPhotoLibrary(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("Error saving image: \(error.localizedDescription)")
            
            let alertController = UIAlertController(title: "Error", message: "Failed to QR Code Image saved to the photo library", preferredStyle: .alert)
            let okAction = UIAlertAction(title: "Ok", style: .default, handler: nil)
            alertController.addAction(okAction)
            present(alertController, animated: true, completion: nil)
        } else {
            print("Image saved to photo library")
            
            let alertController = UIAlertController(title: "Success", message: "OR Code Image saved to the photo library", preferredStyle: .alert)
            let okAction = UIAlertAction(title: "Ok", style: .default, handler: nil)
            alertController.addAction(okAction)
            present(alertController, animated: true, completion: nil)
        }
    }

}

