package com.petcare.service;

import com.petcare.exception.RecursoNoEncontradoException;
import com.petcare.model.Cita;
import com.petcare.model.Mascota;
import com.petcare.repository.CitaRepository;
import com.petcare.repository.MascotaRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CitaService {

    private static final List<String> ESTADOS = List.of("Pendiente", "Completada", "Cancelada");

    private final CitaRepository repository;
    private final MascotaRepository mascotaRepository;

    public CitaService(CitaRepository repository, MascotaRepository mascotaRepository) {
        this.repository = repository;
        this.mascotaRepository = mascotaRepository;
    }

    public List<Cita> listar() {
        return repository.findAllByOrderByFechaHoraAsc();
    }

    public List<Cita> listarPorMascota(Long mascotaId) {
        if (!mascotaRepository.existsById(mascotaId)) {
            throw new RecursoNoEncontradoException("Mascota no encontrada");
        }
        return repository.findByMascotaIdOrderByFechaHoraDesc(mascotaId);
    }

    public Cita buscar(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Cita no encontrada"));
    }

    public Cita guardar(Cita cita) {
        cita.setId(null);
        cita.setMascota(resolverMascota(cita));
        cita.setEstado(normalizarEstado(cita.getEstado()));
        return repository.save(cita);
    }

    public Cita actualizar(Long id, Cita datos) {
        Cita cita = buscar(id);

        cita.setMascota(resolverMascota(datos));
        cita.setVeterinario(datos.getVeterinario());
        cita.setFechaHora(datos.getFechaHora());
        cita.setMotivo(datos.getMotivo());
        cita.setEstado(normalizarEstado(datos.getEstado()));

        return repository.save(cita);
    }

    public void eliminar(Long id) {
        repository.delete(buscar(id));
    }

    private Mascota resolverMascota(Cita cita) {
        if (cita.getMascota() == null || cita.getMascota().getId() == null) {
            throw new IllegalArgumentException("Debes indicar el id de la mascota");
        }
        return mascotaRepository.findById(cita.getMascota().getId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Mascota no encontrada"));
    }

    private String normalizarEstado(String estado) {
        if (estado == null || estado.isBlank()) {
            return "Pendiente";
        }
        for (String valido : ESTADOS) {
            if (valido.equalsIgnoreCase(estado.trim())) {
                return valido;
            }
        }
        throw new IllegalArgumentException("Estado no válido. Usa: Pendiente, Completada o Cancelada");
    }
}