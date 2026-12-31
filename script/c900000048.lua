-- Rage Of The Dovakin
-- Continuous Spell
-- scripted by Hacato
local s,id=GetID()
function s.initial_effect(c)
    -- Activate
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- (1) Once per turn: discard 1, special summon 1 level 4 or lower "Dovakin" from hand or deck; banish it when it leaves the field.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1)
    e1:SetCost(s.spcost)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- (2) Once per duel: If your "Dovakin" card leaves the field because of an opponent's card effect, you may Fusion Summon 1 "Dovakin" Fusion Monster using materials from hand/field/GY.
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_LEAVE_FIELD)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_DUEL) -- once per Duel
    e2:SetCondition(s.fuscon)
    local params={fusfilter=s.fusfilter,matfilter=s.handfieldmat,extrafil=s.extrafil,extraop=s.usegrave}
    e2:SetTarget(Fusion.SummonEffTG(params))
    e2:SetOperation(Fusion.SummonEffOP(params))
    c:RegisterEffect(e2)
end

-- FILTERS & HELPERS
function s.dovfilter(c)
    return c:IsSetCard(0x2411)
end

-- (1) discard cost
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
    local g=Duel.SelectMatchingCard(tp,s.disfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
    Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD)
end

function s.disfilter(c,e,tp)
 return c:IsDiscardable() and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,c,e,tp)
end
-- (1) target
function s.spfilter(c,e,tp)
    return c:IsSetCard(0x2411) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return (Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
            or Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp))
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end

-- (1) operation: special summon and set leave-field redirect to banish
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
    local tc=g:GetFirst()
    if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
        -- banish when leaves field
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
        e1:SetValue(LOCATION_REMOVED)
        tc:RegisterEffect(e1,true)
    end
end

-- (2) condition: check if any "Dovakin" you controlled left the field because of opponent's card effect
function s.cfilter(c,tp)
    return c:IsPreviousSetCard(0x2411)
        and c:GetPreviousControler()==tp
        and c:IsPreviousLocation(LOCATION_ONFIELD)
        and c:IsReason(REASON_EFFECT)
        and c:GetReasonPlayer() and c:GetReasonPlayer()~=tp
end

function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
    return eg and eg:IsExists(s.cfilter,1,nil,tp)
end

-- Standard Fusion effect: material pool hand/field/GY with actual requirements.
function s.fusfilter(c)
 return c:IsSetCard(0x2411) and c:IsType(TYPE_FUSION)
end
function s.handfieldmat(c)
 return c:IsMonster() and c:IsLocation(LOCATION_HAND+LOCATION_MZONE)
end
function s.extrafil(e,tp,mg)
 return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(aux.TRUE),tp,LOCATION_GRAVE,0,nil)
end
function s.usegrave(e,tc,tp,sg)
 -- Printed effect names no new destination for monsters already in the GY;
 -- preserve the existing grave-material behavior, without inventing a banish cost.
 sg:Remove(Card.IsLocation,nil,LOCATION_GRAVE)
end
