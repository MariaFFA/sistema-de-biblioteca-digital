class Api::V1::InstitutionsController < Api::V1::BaseController
    def create
        @institution = Institution.new(institution_params)

        if @institution.save
        render json: @institution, status: :created
        else
        render json: { errors: @institution.errors.full_messages },
                status: :unprocessable_entity
        end
    end

    def index
        @institutions = Institution.order(:nome)
        render json: @institutions.select(:id, :nome)
    end

    private

    def institution_params
        params.require(:institution).permit(:nome, :cidade)
    end
end
