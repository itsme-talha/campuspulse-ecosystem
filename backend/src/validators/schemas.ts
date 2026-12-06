import { z } from 'zod';
import { EventCategory, EventStatus } from '@prisma/client';

export const syncAuthSchema = z.object({
  full_name: z.string().min(2).optional(),
  roll_number: z.string().min(3).optional(),
  department_id: z.string().uuid().optional().nullable(),
  semester: z.number().int().min(1).max(12).optional().nullable(),
  fcm_token: z.string().optional().nullable(),
});

export const createDepartmentSchema = z.object({
  code: z.string().min(2).max(10).transform((v) => v.toUpperCase()),
  name: z.string().min(3).max(100),
});

export const createSocietySchema = z.object({
  name: z.string().min(2).max(100),
  description: z.string().min(5),
  department_id: z.string().uuid().optional().nullable(),
  logo_url: z.string().url().optional().nullable(),
});

export const createCoordinatorSchema = z.object({
  full_name: z.string().min(2),
  email: z.string().email(),
  password: z.string().min(6, 'Temporary password must be at least 6 characters'),
  society_id: z.string().uuid(),
});

export const createEventSchema = z.object({
  title: z.string().min(4).max(150),
  description: z.string().min(10),
  category: z.nativeEnum(EventCategory),
  department_id: z.string().uuid().optional().nullable(),
  venue: z.string().min(2),
  event_date: z.string().datetime(),
  end_date: z.string().datetime(),
  rsvp_deadline: z.string().datetime(),
  max_capacity: z.number().int().positive().optional().nullable(),
  banner_url: z.string().url().optional().nullable(),
});

export const updateEventSchema = z.object({
  title: z.string().min(4).max(150).optional(),
  description: z.string().min(10).optional(),
  venue: z.string().min(2).optional(),
  status: z.nativeEnum(EventStatus).optional(),
  max_capacity: z.number().int().positive().optional().nullable(),
  banner_url: z.string().url().optional().nullable(),
});

export const eventUpdateBroadcastSchema = z.object({
  title: z.string().min(2).max(120),
  message: z.string().min(5),
});

export const askQuestionSchema = z.object({
  question: z.string().min(5).max(500),
});

export const answerQuestionSchema = z.object({
  answer: z.string().min(2).max(1000),
});

export const checkInSchema = z.object({
  ticket_code: z.string().min(4),
});