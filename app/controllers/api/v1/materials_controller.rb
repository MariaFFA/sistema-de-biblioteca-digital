class Api::V1::MaterialsController < Api::V1::BaseController
    before_action :set_material, only: [ :update, :destroy ]
    before_action :check_permission, only: [ :update, :destroy ]

    def index
        @materials = Material.all

        if params[:q].present?
            people_ids = Person.where("nome ILIKE :q", q: "%#{params[:q]}%").pluck(:id)
            inst_ids = Institution.where("nome ILIKE :q", q: "%#{params[:q]}%").pluck(:id)

            @materials = @materials.where(
            "materials.title ILIKE :q OR materials.description ILIKE :q OR " +
            "(materials.author_type = 'Person' AND materials.author_id IN (:people_ids)) OR " +
            "(materials.author_type = 'Institution' AND materials.author_id IN (:inst_ids))",
            q: "%#{params[:q]}%",
            people_ids: people_ids,
            inst_ids: inst_ids
            )
        end

        @materials = @materials.order(created_at: :desc)

        @paginated_materials = @materials.page(params[:page]).per(params[:per_page] || 25)

        materials_attributes = @paginated_materials.map do |material|
        MaterialSerializer.new(material).serializable_hash[:data][:attributes]
        end

        render json: {
        materials: materials_attributes,
        meta: {
            current_page: @paginated_materials.current_page,
            next_page: @paginated_materials.next_page,
            prev_page: @paginated_materials.prev_page,
            total_pages: @paginated_materials.total_pages,
            total_count: @paginated_materials.total_count
        }
        }, status: :ok
    end

    def create
        material_type = material_params[:type]&.safe_constantize

        unless [ Book, Article, Video ].include?(material_type)
        render json: { errors: "Tipo de material inválido. Deve ser 'Book', 'Article' ou 'Video'." },
                status: :unprocessable_entity
        return
        end

        @material = material_type.new(material_params.except(:type))
        @material.user = current_user

        if @material.save
            render json: MaterialSerializer.new(@material).serializable_hash[:data][:attributes],
                   status: :created
        else
            render json: { errors: @material.errors.full_messages },
                    status: :unprocessable_entity
        end
    end

    def update
        if @material.update(material_params)
            render json: MaterialSerializer.new(@material).serializable_hash[:data][:attributes],
                status: :ok
        else
            render json: { errors: @material.errors.full_messages },
                status: :unprocessable_entity
        end
    end

    def destroy
        @material.destroy
        head :no_content
    end

    private

        def material_params
            params.require(:material).permit(
            :type,
            :title,
            :description,
            :status,
            :author_id,
            :author_type,
            :isbn,
            :numero_de_paginas,
            :doi,
            :duracao_minutos
            )
        end

        def set_material
            @material = Material.find(params[:id])
        rescue ActiveRecord::RecordNotFound
            render json: { error: "Material não encontrado" }, status: :not_found
        end

        def check_permission
            if @material.user_id != current_user.id
                render json: { error: "Não autorizado. Você não é o criador deste material." },
                    status: :forbidden # Responde com 403 Forbidden
            end
        end
end
