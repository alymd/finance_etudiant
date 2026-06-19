package com.financeapp.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;


@Service
public class EmailService {

    private static final Logger logger = LoggerFactory.getLogger(EmailService.class);

    @Autowired
    private JavaMailSender mailSender;

    public void sendOtpEmail(String toEmail, String nom, String otp) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(toEmail);
            message.setSubject("Finance Étudiant - Code de vérification");
            message.setText(
                    "Bonjour " + nom + ",\n\n" +
                            "Voici votre code de vérification : " + otp + "\n\n" +
                            "Ce code est valable pendant 5 minutes.\n" +
                            "Si vous n'avez pas demandé ce code, ignorez cet email.\n\n" +
                            "L'équipe Finance Étudiant"
            );
            mailSender.send(message);
            logger.info("Email OTP envoyé avec succès à {}", toEmail);
        } catch (MailException e) {
            logger.error("Échec de l'envoi de l'email à {} : {}", toEmail, e.getMessage());
            logger.warn("===================================================");
            logger.warn(" [FALLBACK] Code OTP pour {} : {}", toEmail, otp);
            logger.warn("===================================================");
        }
    }
}