package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"log/slog"
	"os"
	"strings"
	"time"

	"github.com/alexedwards/argon2id"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/api"
	"pos-platform/backend/internal/config"
	"pos-platform/backend/internal/database"
	"pos-platform/backend/internal/database/sqlc"
)

type openingPeriod struct {
	day    int16
	opens  string
	closes string
}

type restaurantProfile struct {
	name          string
	address       string
	phone         string
	website       string
	descriptionPT string
	descriptionEN string
	aboutPT       string
	aboutEN       string
	hoursPending  bool
	hoursNotePT   string
	hoursNoteEN   string
	periods       []openingPeriod
}

func profiles() []restaurantProfile {
	allDays := []openingPeriod{}
	for day := int16(0); day <= 6; day++ {
		allDays = append(allDays,
			openingPeriod{day: day, opens: "11:30", closes: "15:00"},
			openingPeriod{day: day, opens: "18:00", closes: "22:30"},
		)
	}
	return []restaurantProfile{
		{
			name:          "Brasa de Miraflores",
			address:       "Avenida das Tulipas 29D, 1495-161 Algés",
			phone:         "+351 21 410 7080",
			website:       "https://www.brasamiraflores.pt/en/",
			descriptionPT: "Grelhados no carvão em Algés.",
			descriptionEN: "Charcoal-grilled food in Algés.",
			aboutPT:       "Grelhados no carvão em Algés.",
			aboutEN:       "Charcoal-grilled food in Algés.",
			periods:       allDays,
		},
		{
			name:          "Brasa Quente",
			address:       "R. do Miradouro, Alfragide",
			phone:         "+351 21 801 4047",
			descriptionPT: "Grelhados na brasa, franguinho à Guia, carne e peixe fresco grelhado.",
			descriptionEN: "Charcoal-grilled food, Guia-style roast chicken, fresh grilled meat and fish.",
			aboutPT:       "Grelhados na brasa, franguinho à Guia, carne e peixe fresco grelhado.",
			aboutEN:       "Charcoal-grilled food, Guia-style roast chicken, fresh grilled meat and fish.",
			hoursPending:  true,
			hoursNotePT:   "Aberto todos os dias. Horário exato por confirmar.",
			hoursNoteEN:   "Open daily. Exact hours to be confirmed.",
		},
	}
}

func parseHM(raw string) (pgtype.Time, error) {
	var h, m int
	if _, err := fmt.Sscanf(raw, "%d:%d", &h, &m); err != nil || len(raw) != 5 || h < 0 || h > 23 || m < 0 || m > 59 {
		return pgtype.Time{}, fmt.Errorf("invalid HH:MM %q", raw)
	}
	return pgtype.Time{Microseconds: int64(h)*3600*1_000_000 + int64(m)*60*1_000_000, Valid: true}, nil
}

func hashPIN(pin string) (string, error) {
	pin = strings.TrimSpace(pin)
	if len(pin) < 4 || len(pin) > 8 {
		return "", errors.New("owner PIN must be 4 to 8 digits")
	}
	for _, r := range pin {
		if r < '0' || r > '9' {
			return "", errors.New("owner PIN must contain digits only")
		}
	}
	return argon2id.CreateHash(pin, argon2id.DefaultParams)
}

func main() {
	if err := run(); err != nil {
		slog.Error("import profiler failed", "error", err)
		os.Exit(1)
	}
}

func run() error {
	orgName := flag.String("organization", "Restaurantes", "organization name used only when no organization exists")
	ownerName := flag.String("owner-name", "Proprietário local", "owner name used only when no organization exists")
	ownerEmail := flag.String("owner-email", "", "owner email used only when no organization exists")
	ownerPIN := flag.String("owner-pin", "", "owner PIN used only when no organization exists")
	flag.Parse()

	cfg, err := config.Load()
	if err != nil {
		return err
	}
	logger := slog.New(slog.NewTextHandler(os.Stdout, &slog.HandlerOptions{Level: slog.LevelInfo}))
	ctx, cancel := context.WithTimeout(context.Background(), 60*time.Second)
	defer cancel()

	pool, err := database.Connect(ctx, cfg.DB, logger)
	if err != nil {
		return err
	}
	defer pool.Close()
	if err := database.Migrate(ctx, pool, logger); err != nil {
		return err
	}

	org, err := resolveOrganization(ctx, pool, logger, strings.TrimSpace(*orgName), strings.TrimSpace(*ownerName), strings.TrimSpace(*ownerEmail), strings.TrimSpace(*ownerPIN))
	if err != nil {
		return err
	}

	inserted, skipped := 0, 0
	for _, p := range profiles() {
		exists, err := restaurantExists(ctx, pool, org.ID, p.name)
		if err != nil {
			return err
		}
		if exists {
			logger.Info("profile already exists, left untouched", "restaurant", p.name)
			skipped++
			continue
		}
		if err := insertProfile(ctx, pool, org.ID, p); err != nil {
			return fmt.Errorf("insert %s: %w", p.name, err)
		}
		logger.Info("profile inserted", "restaurant", p.name, "hours_pending", p.hoursPending)
		inserted++
	}
	fmt.Printf("Profiles: %d inserted, %d already present (not overwritten). Organization: %s (%s)\n", inserted, skipped, org.Name, org.ID)
	return nil
}

func resolveOrganization(ctx context.Context, pool *pgxpool.Pool, logger *slog.Logger, orgName, ownerName, ownerEmail, ownerPIN string) (sqlc.Organization, error) {
	q := sqlc.New(pool)
	orgs, err := q.ListOrganizations(ctx)
	if err != nil {
		return sqlc.Organization{}, err
	}
	if len(orgs) > 0 {
		return orgs[0], nil
	}
	if ownerEmail == "" || ownerPIN == "" {
		return sqlc.Organization{}, errors.New("no organization exists yet: complete first-run setup in Flutter Admin, or pass -owner-email and -owner-pin to create the initial local owner")
	}
	if !strings.Contains(ownerEmail, "@") {
		return sqlc.Organization{}, errors.New("owner-email must be a valid email address")
	}
	pinHash, err := hashPIN(ownerPIN)
	if err != nil {
		return sqlc.Organization{}, err
	}
	var org sqlc.Organization
	txErr := withTx(ctx, pool, func(tx pgx.Tx) error {
		qtx := q.WithTx(tx)
		if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(7742002)"); err != nil {
			return err
		}
		orgs, err := qtx.ListOrganizations(ctx)
		if err != nil {
			return err
		}
		if len(orgs) > 0 {
			org = orgs[0]
			return nil
		}
		created, err := qtx.CreateOrganization(ctx, orgName)
		if err != nil {
			return err
		}
		if _, err := qtx.CreateUser(ctx, sqlc.CreateUserParams{
			OrganizationID: created.ID, Name: ownerName, Email: strings.ToLower(ownerEmail), PinHash: pinHash, IsOwner: true,
		}); err != nil {
			return err
		}
		org = created
		return nil
	})
	if txErr != nil {
		return sqlc.Organization{}, txErr
	}
	logger.Info("created initial organization and local owner", "organization", org.Name, "owner_email", strings.ToLower(ownerEmail))
	return org, nil
}

func withTx(ctx context.Context, pool *pgxpool.Pool, fn func(pgx.Tx) error) error {
	tx, err := pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if err := fn(tx); err != nil {
		return err
	}
	return tx.Commit(ctx)
}

func restaurantExists(ctx context.Context, pool *pgxpool.Pool, orgID uuid.UUID, name string) (bool, error) {
	var id uuid.UUID
	err := pool.QueryRow(ctx, `SELECT id FROM restaurants WHERE organization_id = $1 AND lower(btrim(name)) = lower(btrim($2)) LIMIT 1`, orgID, name).Scan(&id)
	if errors.Is(err, pgx.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return true, nil
}

func insertProfile(ctx context.Context, pool *pgxpool.Pool, orgID uuid.UUID, p restaurantProfile) error {
	return withTx(ctx, pool, func(tx pgx.Tx) error {
		qtx := sqlc.New(pool).WithTx(tx)
		rest, err := qtx.CreateRestaurant(ctx, sqlc.CreateRestaurantParams{
			OrganizationID:                orgID,
			Name:                          p.name,
			Address:                       p.address,
			Phone:                         p.phone,
			Email:                         "",
			Currency:                      "EUR",
			Timezone:                      "Europe/Lisbon",
			TakeawayEnabled:               true,
			ReservationsEnabled:           true,
			QrOrderingEnabled:             false,
			LogoUrl:                       "",
			PickupLeadMinutes:             15,
			PickupSlotMinutes:             15,
			PickupMaxOrdersPerSlot:        5,
			PickupMaxAheadDays:            7,
			CustomerOrdersRequireApproval: true,
			QrOrdersRequireApproval:       false,
			ReservationDurationMinutes:    90,
			ReservationBufferMinutes:      15,
			ReservationSlotMinutes:        30,
			ReservationMaxAheadDays:       30,
			ReservationMinPartySize:       1,
			ReservationMaxPartySize:       20,
			ReservationsRequireApproval:   false,
		})
		if err != nil {
			return err
		}
		if _, err := qtx.UpdateRestaurantContent(ctx, sqlc.UpdateRestaurantContentParams{
			ID: rest.ID, DescriptionPt: p.descriptionPT, DescriptionEn: p.descriptionEN,
			AboutPt: p.aboutPT, AboutEn: p.aboutEN, WebsiteUrl: p.website, MapUrl: "",
			HoursPending: p.hoursPending, HoursNotePt: p.hoursNotePT, HoursNoteEn: p.hoursNoteEN,
			WebsitePublished: true,
		}); err != nil {
			return err
		}
		if err := qtx.DeleteOpeningHours(ctx, rest.ID); err != nil {
			return err
		}
		byDay := map[int16][]openingPeriod{}
		for _, period := range p.periods {
			byDay[period.day] = append(byDay[period.day], period)
		}
		for day := int16(0); day <= 6; day++ {
			dayPeriods := byDay[day]
			if len(dayPeriods) == 0 {
				opens, _ := parseHM("09:00")
				closes, _ := parseHM("17:00")
				if err := qtx.InsertOpeningHour(ctx, sqlc.InsertOpeningHourParams{
					RestaurantID: rest.ID, DayOfWeek: day, Service: "lunch", OpensAt: opens, ClosesAt: closes, Closed: true,
				}); err != nil {
					return err
				}
				continue
			}
			services := []string{"lunch", "dinner"}
			for i, period := range dayPeriods {
				opens, err := parseHM(period.opens)
				if err != nil {
					return err
				}
				closes, err := parseHM(period.closes)
				if err != nil {
					return err
				}
				if i < 2 {
					if err := qtx.InsertOpeningHour(ctx, sqlc.InsertOpeningHourParams{
						RestaurantID: rest.ID, DayOfWeek: day, Service: services[i], OpensAt: opens, ClosesAt: closes, Closed: false,
					}); err != nil {
						return err
					}
				}
				if _, err := qtx.InsertOpeningPeriod(ctx, sqlc.InsertOpeningPeriodParams{
					RestaurantID: rest.ID, DayOfWeek: day, OpensAt: opens, ClosesAt: closes, SortOrder: int32(i), Service: "all",
				}); err != nil {
					return err
				}
			}
		}
		for _, menu := range []struct{ typ, name string }{{"dine_in", "Dine-In"}, {"takeaway", "Takeaway"}} {
			created, err := qtx.UpsertMenu(ctx, sqlc.UpsertMenuParams{RestaurantID: rest.ID, Type: menu.typ, Name: menu.name})
			if err != nil {
				return err
			}
			if _, err := api.PublishMenu(ctx, qtx, created.ID, uuid.Nil, "Initial profile import"); err != nil {
				return err
			}
		}
		return nil
	})
}
