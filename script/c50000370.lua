--Gorock Fusion
local s,id=GetID()
function s.initial_effect(c)
    --Any Fusion Monster, but the materials must be Flip monsters and are banished.
    local e1=Fusion.CreateSummonEff({handler=c,matfilter=s.matfilter,extrafil=s.fextra,extraop=Fusion.BanishMaterial,extratg=s.extratg})
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_REMOVE)
    c:RegisterEffect(e1)
    --Opponent's turn: banish from GY and turn face-down monsters to the opposite battle position.
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_POSITION)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetCountLimit(1,id)
    e2:SetCondition(function(e,tp) return Duel.GetTurnPlayer()~=tp end)
    e2:SetCost(Cost.SelfBanish)
    e2:SetTarget(s.postg)
    e2:SetOperation(s.posop)
    c:RegisterEffect(e2)
end
function s.matfilter(c)
    return c:IsMonster() and c:IsType(TYPE_FLIP) and c:IsAbleToRemove() and c:IsLocation(LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE)
end
function s.fcheck(tp,sg,fc)
    return sg:FilterCount(s.matfilter,nil)==#sg
end
function s.fextra(e,tp,mg)
    if not Duel.IsPlayerAffectedByEffect(tp,CARD_SPIRIT_ELIMINATION) then
        return Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_GRAVE,0,nil),s.fcheck
    end
    return nil,s.fcheck
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE)
end
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetMatchingGroup(Card.IsFacedown,tp,LOCATION_MZONE,0,nil)
    if chk==0 then return #g>0 end
    Duel.SetOperationInfo(0,CATEGORY_POSITION,g,#g,0,0)
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(Card.IsFacedown,tp,LOCATION_MZONE,0,nil)
    if #g>0 then
        Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
    end
end
