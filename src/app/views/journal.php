<?php if ($erreur): ?><p class="error"><?= h($erreur) ?></p><?php endif ?>

<form method="get" action="/">
    <label for="date">Filtrer par date</label>
    <input id="date" type="date" name="date" value="<?= h($date) ?>">
    <button type="submit">Afficher</button>
    <?php if ($date !== ''): ?> <a href="/">Voir toutes les dates</a><?php endif ?>
</form>

<table>
    <thead>
        <tr>
            <th>Date</th>
            <th>Tracteur</th>
            <th>Chauffeur</th>
            <th>Hectares travaillés</th>
            <th>Montant recette</th>
            <th>Montant gasoil</th>
        </tr>
    </thead>
    <tbody>
        <?php foreach ($journalier as $ligne): ?>
            <tr>
                <td><?= h($ligne['date_jour']) ?></td>
                <td><?= h($ligne['immatriculation']) ?></td>
                <td><?= h($ligne['chauffeur']) ?></td>
                <td><?= h($ligne['hectares_travailles']) ?> ha</td>
                <td><?= ari($ligne['montant_recette']) ?></td>
                <td><?= ari($ligne['montant_gasoil']) ?></td>
            </tr>
        <?php endforeach ?>
        <?php if ($journalier === []): ?>
            <tr><td colspan="6">Aucune activité pour cette date.</td></tr>
        <?php endif ?>
    </tbody>
</table>
