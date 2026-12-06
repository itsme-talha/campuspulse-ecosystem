import { Router } from 'express';
import { Role } from '@prisma/client';
import { requireAuth, requireRole } from '../middleware/auth.middleware';
import { EventController } from '../controllers/event.controller';

const router = Router();
router.use(requireAuth);

router.get('/', EventController.listEvents);
router.get('/my/coordinator', requireRole(Role.COORDINATOR), EventController.getCoordinatorEvents);
router.get('/:id', EventController.getEventById);

router.post('/', requireRole(Role.COORDINATOR), EventController.createEvent);
router.patch('/:id', requireRole(Role.COORDINATOR), EventController.updateEvent);
router.delete('/:id', requireRole(Role.COORDINATOR), EventController.deleteEvent);

router.post('/:id/rsvp', requireRole(Role.STUDENT), EventController.rsvp);
router.delete('/:id/rsvp', requireRole(Role.STUDENT), EventController.cancelRsvp);

router.get('/:id/attendees', requireRole(Role.COORDINATOR), EventController.getAttendees);
router.post('/:id/check-in', requireRole(Role.COORDINATOR), EventController.checkIn);

router.post('/:id/bookmark', requireRole(Role.STUDENT), EventController.toggleBookmark);
router.post('/:id/updates', requireRole(Role.COORDINATOR), EventController.postBroadcastUpdate);
router.post('/:id/questions', requireRole(Role.STUDENT), EventController.askQuestion);
router.patch('/:id/questions/:qid', requireRole(Role.COORDINATOR), EventController.answerQuestion);

export default router;