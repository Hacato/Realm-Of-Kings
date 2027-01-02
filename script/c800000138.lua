-- SZS Synchrogazer
-- Corrected Synchro procedure by Maren Vale
local s,id=GetID()
local SET=0x2406
s.listed_series={SET}

function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_SPSUMMON)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetCondition(s.condition)
    e:SetTarget(s.target)
    e:SetOperation(s.activate)
    c:RegisterEffect(e)
end

function s.condition(e,tp)
    return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsType,TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK),tp,0,LOCATION_MZONE,1,nil)
end

function s.synfilter(c,mc,mg)
    return c:IsType(TYPE_SYNCHRO) and c:IsSetCard(SET) and c:IsSynchroSummonable(mc,mg)
end

function s.fieldfilter(c)
    return c:IsFaceup() and c:IsMonster()
end

-- Include the prospective hand monster in the candidate material group.
-- The native procedure handles actual levels, Tuner substitutions, restrictions and zones.
function s.spfilter(c,e,tp)
    if not (c:IsLevel(4) and c:IsSetCard(SET) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)) then return false end
    local mg=Duel.GetMatchingGroup(s.fieldfilter,tp,LOCATION_MZONE,0,nil)
    mg:AddCard(c)
    return Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,c,mg)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end

function s.synmonster(c,tp)
    return c:IsControler(tp) and c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsSetCard(SET)
end

function s.handtarget(e,c)
    return c:IsSetCard(SET) and c:IsMonster()
end
function s.handvalue(e,mc,sc)
    return sc and sc:IsType(TYPE_SYNCHRO) and sc:IsSetCard(SET)
end

function s.immune(e,te)
    if not te or te:GetOwnerPlayer()==e:GetHandlerPlayer() or not te:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
    local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
    return g and g:IsContains(e:GetHandler())
end

function s.buff(g,tp,c,protect)
    local ct=Duel.GetMatchingGroupCount(s.synmonster,tp,LOCATION_MZONE,0,nil,tp)
    for tc in g:Iter() do
        local atk=Effect.CreateEffect(c)
        atk:SetType(EFFECT_TYPE_SINGLE)
        atk:SetCode(EFFECT_UPDATE_ATTACK)
        atk:SetValue(500*ct)
        atk:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
        tc:RegisterEffect(atk)
        if protect and tc:IsSummonType(SUMMON_TYPE_SYNCHRO) then
            local imm=Effect.CreateEffect(c)
            imm:SetType(EFFECT_TYPE_SINGLE)
            imm:SetCode(EFFECT_IMMUNE_EFFECT)
            imm:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
            imm:SetRange(LOCATION_MZONE)
            imm:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
            imm:SetValue(s.immune)
            tc:RegisterEffect(imm)
        end
    end
end

-- Only successful Synchro Summoning unlocks the rest of the effect.
-- Duel.SynchroSummon is deferred until the chain finishes, so watch its success event.
function s.unlock(e,tp,eg,ep,ev,re,r,rp)
    local sc=e:GetLabelObject()
    if not sc or not eg:IsContains(sc) or not sc:IsSummonType(SUMMON_TYPE_SYNCHRO) or not s.synmonster(sc,tp) then return end
    local c=e:GetHandler()
    local protect=e:GetLabel()==1
    local he=Effect.CreateEffect(c)
    he:SetType(EFFECT_TYPE_FIELD)
    he:SetCode(EFFECT_SYNCHRO_MAT_FROM_HAND)
    he:SetTargetRange(LOCATION_HAND,0)
    he:SetTarget(s.handtarget)
    he:SetValue(s.handvalue)
    he:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(he,tp)
    s.buff(Group.FromCards(sc),tp,c,protect)
    local ge=Effect.CreateEffect(c)
    ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    ge:SetCode(EVENT_SPSUMMON_SUCCESS)
    ge:SetLabel(protect and 1 or 0)
    ge:SetOperation(function(e,tp,eg)
        local g=eg:Filter(s.synmonster,nil,tp)
        if #g>0 then s.buff(g,tp,e:GetHandler(),e:GetLabel()==1) end
    end)
    ge:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(ge,tp)
    e:Reset()
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local mc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
    if not mc or Duel.SpecialSummon(mc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
    if not mc:IsFaceup() or not mc:IsControler(tp) or not mc:IsLocation(LOCATION_MZONE) then return end
    local mg=Duel.GetMatchingGroup(s.fieldfilter,tp,LOCATION_MZONE,0,nil)
    local g=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,mc,mg)
    if #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sc=g:Select(tp,1,1,nil):GetFirst()
    if not sc then return end
    local ge=Effect.CreateEffect(e:GetHandler())
    ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    ge:SetCode(EVENT_SPSUMMON_SUCCESS)
    ge:SetLabelObject(sc)
    ge:SetLabel(Duel.GetTurnPlayer()~=tp and 1 or 0)
    ge:SetOperation(s.unlock)
    ge:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(ge,tp)
    Duel.SynchroSummon(tp,sc,mc,mg)
end
