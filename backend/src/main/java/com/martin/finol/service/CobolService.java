package com.martin.finol.service;

import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

@Service
public class CobolService {

    private static final MathContext MC = MathContext.DECIMAL64;

    /**
     * Stub Java — mêmes formules que le futur binaire COBOL.
     * Remplacer le corps par un appel ProcessBuilder quand le .cob sera prêt.
     */
    public BigDecimal calculer(String typeCalcul, BigDecimal montant, BigDecimal taux, Integer dureeMois) {
        return switch (typeCalcul) {
            case "PRET" -> calculerPret(montant, taux, dureeMois);
            case "COTIS" -> calculerCotisation(montant, taux, dureeMois);
            case "INTERET" -> calculerInteret(montant, taux, dureeMois);
            case "PENALITE" -> calculerPenalite(montant, taux);
            default -> throw new IllegalArgumentException("Type de calcul inconnu : " + typeCalcul);
        };
    }

    // Mensualité d'un prêt : M = C * (t / (1 - (1+t)^-n))
    // t = taux mensuel, n = durée en mois
    private BigDecimal calculerPret(BigDecimal capital, BigDecimal tauxAnnuel, Integer dureeMois) {
        BigDecimal tauxMensuel = tauxAnnuel.divide(BigDecimal.valueOf(12), MC);
        BigDecimal unPlusTaux = BigDecimal.ONE.add(tauxMensuel);
        BigDecimal puissance = unPlusTaux.pow(dureeMois, MC);
        BigDecimal numerateur = capital.multiply(tauxMensuel, MC).multiply(puissance, MC);
        BigDecimal denominateur = puissance.subtract(BigDecimal.ONE);
        return numerateur.divide(denominateur, 2, RoundingMode.HALF_UP);
    }

    // Prime d'assurance : montant * taux / 12 * durée
    private BigDecimal calculerCotisation(BigDecimal montant, BigDecimal taux, Integer dureeMois) {
        return montant.multiply(taux, MC)
                .divide(BigDecimal.valueOf(12), MC)
                .multiply(BigDecimal.valueOf(dureeMois), MC)
                .setScale(2, RoundingMode.HALF_UP);
    }

    // Intérêts composés : montant * (1 + taux/12)^durée - montant
    private BigDecimal calculerInteret(BigDecimal montant, BigDecimal taux, Integer dureeMois) {
        BigDecimal tauxMensuel = taux.divide(BigDecimal.valueOf(12), MC);
        BigDecimal facteur = BigDecimal.ONE.add(tauxMensuel).pow(dureeMois, MC);
        return montant.multiply(facteur, MC).subtract(montant).setScale(2, RoundingMode.HALF_UP);
    }

    // Pénalité de retard : montant * taux
    private BigDecimal calculerPenalite(BigDecimal montant, BigDecimal taux) {
        return montant.multiply(taux, MC).setScale(2, RoundingMode.HALF_UP);
    }
}
