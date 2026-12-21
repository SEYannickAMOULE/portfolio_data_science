-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1:3306
-- Généré le : mer. 22 avr. 2026 à 11:26
-- Version du serveur : 9.1.0
-- Version de PHP : 8.3.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `examen`
--

DELIMITER $$
--
-- Procédures
--
DROP PROCEDURE IF EXISTS `transaction_ajout`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `transaction_ajout` (IN `p_montant` DECIMAL(15,2), IN `p_date` DATE, IN `p_id_produit` INT, IN `p_id_region` INT, IN `p_nouvelle_inflation` DECIMAL(5,2))   begin
start transaction;
insert into consommation (montant, date_mesure, id_produit, id_region)
values (p_montant, p_date, p_id_produit, p_id_region);
update indicateur 
set valeur = p_nouvelle_inflation where id_region = p_id_region and type_indicateur = 'Inflation' and annee = year(p_date);
if p_nouvelle_inflation < 0 or p_nouvelle_inflation > 50 THEN
rollback;
select ' Echec : Inflation incohérente (0-50%). Transaction annulée.' as Resultat;
else
commit;
select 'Succès : Consommation ajoutée et inflation mise à jour.' as Resultat;
end if;
end$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `consommation`
--

DROP TABLE IF EXISTS `consommation`;
CREATE TABLE IF NOT EXISTS `consommation` (
  `id_conso` int NOT NULL AUTO_INCREMENT,
  `montant` decimal(15,2) NOT NULL,
  `date_mesure` date NOT NULL,
  `id_produit` int NOT NULL,
  `id_region` int NOT NULL,
  PRIMARY KEY (`id_conso`),
  KEY `fk_conso_produit` (`id_produit`),
  KEY `fk_conso_region` (`id_region`)
) ENGINE=MyISAM AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `consommation`
--

INSERT INTO `consommation` (`id_conso`, `montant`, `date_mesure`, `id_produit`, `id_region`) VALUES
(1, 1500.00, '2024-01-15', 1, 1),
(2, 2000.00, '2024-02-20', 1, 3),
(3, 1800.00, '2024-03-10', 1, 1),
(4, 5000.00, '2024-01-05', 4, 1),
(5, 3500.00, '2024-02-10', 4, 3),
(6, 6000.00, '2024-03-15', 4, 1),
(7, 12000.00, '2024-01-30', 5, 1),
(8, 8000.00, '2024-02-25', 5, 3),
(9, 25000.00, '2024-03-01', 6, 3),
(10, 15000.00, '2024-03-05', 6, 2),
(11, 45000.00, '2024-04-01', 3, 3),
(12, 22000.00, '2024-04-10', 3, 1),
(13, 800.00, '2024-05-01', 2, 2),
(14, 1200.00, '2024-05-15', 2, 1),
(15, 900.00, '2024-06-01', 2, 2),
(16, 15000.00, '2026-04-15', 1, 1),
(17, 12000.00, '2026-04-18', 1, 1),
(18, 8000.00, '2026-04-21', 6, 3),
(19, 8000.00, '2026-04-21', 6, 3),
(20, 10000.00, '2026-04-21', 7, 1);

-- --------------------------------------------------------

--
-- Structure de la table `indicateur`
--

DROP TABLE IF EXISTS `indicateur`;
CREATE TABLE IF NOT EXISTS `indicateur` (
  `id_indicateur` int NOT NULL AUTO_INCREMENT COMMENT 'Identifiant unique de la mesure',
  `type_indicateur` enum('PIB','Inflation','Chomage') NOT NULL COMMENT 'Type d''indicateur économique',
  `valeur` decimal(15,2) NOT NULL COMMENT 'Valeur mesurée',
  `annee` year NOT NULL COMMENT 'Année de la mesure',
  `id_region` int NOT NULL COMMENT 'Référence à la région concernée',
  PRIMARY KEY (`id_indicateur`),
  KEY `fk_indicateur_region` (`id_region`)
) ENGINE=MyISAM AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `indicateur`
--

INSERT INTO `indicateur` (`id_indicateur`, `type_indicateur`, `valeur`, `annee`, `id_region`) VALUES
(1, 'PIB', 8500.50, '2024', 1),
(2, 'Inflation', 2.50, '2024', 1),
(3, 'PIB', 9200.00, '2025', 1),
(4, 'Inflation', 3.10, '2025', 1),
(5, 'PIB', 3200.75, '2024', 2),
(6, 'Inflation', 1.80, '2024', 2),
(7, 'PIB', 12000.00, '2024', 3),
(8, 'Inflation', 4.20, '2024', 3),
(9, 'PIB', 13100.00, '2025', 3),
(10, 'Inflation', 5.00, '2025', 3),
(11, 'Inflation', 2.50, '2026', 1);

--
-- Déclencheurs `indicateur`
--
DROP TRIGGER IF EXISTS `inflation_positive`;
DELIMITER $$
CREATE TRIGGER `inflation_positive` BEFORE INSERT ON `indicateur` FOR EACH ROW begin
if new.type_indicateur = 'Inflation' and new.valeur < 0 THEN
signal sqlstate '45000'
SET MESSAGE_TEXT = '? Erreur métier : L'inflation ne peut pas être négative.';
end if;
end
$$
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_inflation_positive`;
DELIMITER $$
CREATE TRIGGER `trg_inflation_positive` BEFORE INSERT ON `indicateur` FOR EACH ROW begin
if new.type_indicateur = 'Inflation' and new.valeur < 0 THEN
signal sqlstate '45000'
SET MESSAGE_TEXT = '? Erreur métier : L'inflation ne peut pas être négative.';
end if;
end
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `pays`
--

DROP TABLE IF EXISTS `pays`;
CREATE TABLE IF NOT EXISTS `pays` (
  `id_pays` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(100) NOT NULL,
  `code_iso` char(3) NOT NULL,
  PRIMARY KEY (`id_pays`),
  UNIQUE KEY `uk_code_iso` (`code_iso`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `pays`
--

INSERT INTO `pays` (`id_pays`, `nom`, `code_iso`) VALUES
(1, 'Sénégal', 'SEN'),
(2, 'Côte d\'Ivoire', 'CIV');

-- --------------------------------------------------------

--
-- Structure de la table `produit`
--

DROP TABLE IF EXISTS `produit`;
CREATE TABLE IF NOT EXISTS `produit` (
  `id_produit` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(100) NOT NULL,
  `id_secteur` int NOT NULL,
  PRIMARY KEY (`id_produit`),
  KEY `fk_produit_secteur` (`id_secteur`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `produit`
--

INSERT INTO `produit` (`id_produit`, `nom`, `id_secteur`) VALUES
(1, 'Riz', 1),
(2, 'Arachide', 1),
(3, 'Ciment', 2),
(4, 'Téléphonie Mobile', 3),
(5, 'Électricité', 4),
(6, 'Essence', 4);

-- --------------------------------------------------------

--
-- Structure de la table `region`
--

DROP TABLE IF EXISTS `region`;
CREATE TABLE IF NOT EXISTS `region` (
  `id_region` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(100) NOT NULL,
  `id_pays` int NOT NULL,
  PRIMARY KEY (`id_region`),
  KEY `fk_region_pays` (`id_pays`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `region`
--

INSERT INTO `region` (`id_region`, `nom`, `id_pays`) VALUES
(1, 'Dakar', 1),
(2, 'Thiès', 1),
(3, 'Abidjan', 2),
(4, 'Yamoussoukro', 2);

-- --------------------------------------------------------

--
-- Structure de la table `secteur`
--

DROP TABLE IF EXISTS `secteur`;
CREATE TABLE IF NOT EXISTS `secteur` (
  `id_secteur` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(100) NOT NULL,
  PRIMARY KEY (`id_secteur`),
  UNIQUE KEY `uk_nom_secteur` (`nom`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `secteur`
--

INSERT INTO `secteur` (`id_secteur`, `nom`) VALUES
(1, 'Agriculture'),
(4, 'Énergie'),
(2, 'Industrie'),
(3, 'Services');

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `vue_analyse_macro`
-- (Voir ci-dessous la vue réelle)
--
DROP VIEW IF EXISTS `vue_analyse_macro`;
CREATE TABLE IF NOT EXISTS `vue_analyse_macro` (
`Annee` year
,`Consommation_Totale_Millions_CFA` decimal(37,2)
,`Inflation_Pourcent` decimal(15,2)
,`Pays` varchar(100)
,`PIB_Millions_CFA` decimal(15,2)
,`Region` varchar(100)
);

-- --------------------------------------------------------

--
-- Structure de la vue `vue_analyse_macro`
--
DROP TABLE IF EXISTS `vue_analyse_macro`;

DROP VIEW IF EXISTS `vue_analyse_macro`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vue_analyse_macro`  AS SELECT `p`.`nom` AS `Pays`, `r`.`nom` AS `Region`, `i`.`annee` AS `Annee`, max((case when (`i`.`type_indicateur` = 'PIB') then `i`.`valeur` end)) AS `PIB_Millions_CFA`, max((case when (`i`.`type_indicateur` = 'Inflation') then `i`.`valeur` end)) AS `Inflation_Pourcent`, coalesce((select sum(`c`.`montant`) from `consommation` `c` where ((`c`.`id_region` = `r`.`id_region`) and (year(`c`.`date_mesure`) = `i`.`annee`))),0) AS `Consommation_Totale_Millions_CFA` FROM ((`region` `r` join `pays` `p` on((`r`.`id_pays` = `p`.`id_pays`))) left join `indicateur` `i` on((`r`.`id_region` = `i`.`id_region`))) GROUP BY `p`.`id_pays`, `p`.`nom`, `r`.`id_region`, `r`.`nom`, `i`.`annee` ORDER BY `p`.`nom` ASC, `r`.`nom` ASC, `i`.`annee` ASC ;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `produit`
--
ALTER TABLE `produit`
  ADD CONSTRAINT `fk_produit_secteur` FOREIGN KEY (`id_secteur`) REFERENCES `secteur` (`id_secteur`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Contraintes pour la table `region`
--
ALTER TABLE `region`
  ADD CONSTRAINT `fk_region_pays` FOREIGN KEY (`id_pays`) REFERENCES `pays` (`id_pays`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
