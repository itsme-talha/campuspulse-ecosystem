import { Router } from 'express';
import { Role } from '@prisma/client';
import { requireAuth, requireRole } from '../middleware/auth.middleware';
import { AdminController } from '../controllers/admin.controller';

const router = Router();
router.use(requireAuth, requireRole(Role.ADMIN));

router.get('/stats', AdminController.getStats);

router.get('/departments', AdminController.getDepartments);
router.post('/departments', AdminController.createDepartment);
router.patch('/departments/:id/toggle', AdminController.toggleDepartment);

router.get('/societies', AdminController.getSocieties);
router.post('/societies', AdminController.createSociety);
router.patch('/societies/:id/toggle', AdminController.toggleSociety);

router.get('/coordinators', AdminController.getCoordinators);
router.post('/coordinators', AdminController.createCoordinator);

router.get('/students', AdminController.getStudents);
router.patch('/users/:id/status', AdminController.toggleUserStatus);

router.get('/events', AdminController.getAllEvents);
router.patch('/events/:id/pin', AdminController.toggleEventPin);
router.delete('/events/:id', AdminController.deleteEvent);

router.get('/audit-logs', AdminController.getAuditLogs);

export default router;