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
            <th>Bénéfice</th>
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
                <td><?= ari($ligne['benefice']) ?></td>
            </tr>
        <?php endforeach ?>
        <?php if ($journalier === []): ?>
            <tr><td colspan="7">Aucune activité pour cette date.</td></tr>
        <?php endif ?>
    </tbody>
</table>

<section>
    <h2>Bénéfice total par tracteur</h2>
    <table>
        <thead><tr><th>Tracteur</th><th>Bénéfice total</th></tr></thead>
        <tbody>
        <?php foreach ($beneficesTracteurs as $ligne): ?>
            <tr>
                <td><?= h($ligne['immatriculation']) ?></td>
                <td><?= ari($ligne['benefice']) ?></td>
            </tr>
        <?php endforeach ?>
        </tbody>
    </table>

    <h2>Bénéfice total par jour</h2>
    <table>
        <thead><tr><th>Date</th><th>Bénéfice total</th></tr></thead>
        <tbody>
        <?php foreach ($beneficesJours as $ligne): ?>
            <tr>
                <td><?= h($ligne['date_jour']) ?></td>
                <td><?= ari($ligne['benefice']) ?></td>
            </tr>
        <?php endforeach ?>
        </tbody>
    </table>
</section>

<section>
    <h2>Tracteurs disponibles</h2>
    <form method="get" action="/journal">
        <label for="availability-date">Date</label>
        <input id="availability-date" type="date" name="date" value="<?= h($dateDisponibilite) ?>" required>
        <button type="submit">Vérifier</button>
    </form>
    <p>Disponibles le <?= h($dateDisponibilite) ?> :</p>
    <ul>
        <?php foreach ($disponibles as $tracteur): ?>
            <li><?= h($tracteur['immatriculation']) ?></li>
        <?php endforeach ?>
        <?php if ($disponibles === []): ?>
            <li>Aucun tracteur disponible.</li>
        <?php endif ?>
    </ul>
</section>
