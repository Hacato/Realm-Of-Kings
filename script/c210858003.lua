--Red-Eyes Blade of Chaos
local s,id=GetID()
function s.initial_effect(c)
	local e1=Ritual.CreateProc({handler=c,lvtype=RITPROC_GREATER,filter=s.ritualfil,extrafil=s.extrafil,customoperation=s.ritop,matfilter=s.forcedgroup,extratg=s.extratg})
	e1:SetCountLimit(1,id)
	c:RegisterEffect(e1)
    --To hand
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_HAND)
    e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.thcon)
    e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_names={210858001}
s.listed_series={0x3b}
function s.ritualfil(c)
	return c:IsRace(RACE_DRAGON) and c:IsRitualMonster()
end
function s.exfilter0(c)
    return c:IsSetCard(SET_RED_EYES) and c:IsMonster() and c:HasLevel() and c:IsAbleToGrave() and c:IsAbleToGraveAsCost()
end
function s.extrafil(e,tp,eg,ep,ev,re,r,rp,chk)
    return Duel.GetMatchingGroup(s.exfilter0,tp,LOCATION_DECK,0,nil)
end
function s.forcedgroup(c,e,tp)
    return c:IsControler(tp) and (c:IsLocation(LOCATION_HAND|LOCATION_MZONE) or (c:IsLocation(LOCATION_DECK) and s.exfilter0(c)))
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
    local mg=Duel.GetRitualMaterial(tp)
    local dg=s.extrafil(e,tp,eg,ep,ev,re,r,rp,chk)
    Ritual.CheckMatFilter(s.forcedgroup,e,tp,mg,dg)
    if #dg>0 and Duel.IsExistingMatchingCard(Ritual.Filter,tp,LOCATION_HAND,0,1,nil,s.ritualfil,RITPROC_GREATER,e,tp,mg,dg,
        function(e,tp,sg,sc) return sg:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) end,nil,nil,nil,POS_FACEUP) then
        Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
    end
end
function s.ritop(mg,e,tp,eg,ep,ev,re,r,rp,tc)
    tc:SetMaterial(mg)
    local dg=mg:Filter(Card.IsLocation,nil,LOCATION_DECK)
    local rg=mg-dg
    local released=true
    if #rg>0 then
        Duel.ReleaseRitualMaterial(rg)
        released=rg:FilterCount(function(c) return c:IsReason(REASON_RELEASE) and c:IsReason(REASON_RITUAL) and not c:IsLocation(LOCATION_HAND|LOCATION_MZONE) end,nil)==#rg
    end
    local sent=true
    local lock=false
    if #dg>0 then
        Duel.SendtoGrave(dg,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
        sent=dg:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)==#dg
        lock=dg:IsExists(function(c) return c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_EFFECT) end,1,nil)
    end
    if released and sent then
        Duel.BreakEffect()
        if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then tc:CompleteProcedure() end
    end
    if lock then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetDescription(aux.Stringid(id,0))
        e1:SetType(EFFECT_TYPE_FIELD)
        e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
        e1:SetTargetRange(1,0)
        e1:SetReset(RESET_PHASE|PHASE_END)
        Duel.RegisterEffect(e1,tp)
    end
end
function s.cfilter(c,tp)
    return c:IsCode(210858001) and c:IsControler(tp) and c:IsLocation(LOCATION_HAND) and not c:IsReason(REASON_DRAW)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
    return not e:GetHandler():IsHasEffect(EFFECT_NECRO_VALLEY) and eg:IsExists(s.cfilter,1,nil,tp)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=eg:Filter(s.cfilter,nil,tp)
    if chk==0 then return #g>0 and g:FilterCount(Card.IsDiscardable,nil)==#g end
    Duel.SendtoGrave(g,REASON_COST|REASON_DISCARD)
end
function s.thfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsRitualMonster() and c:GetAttack()<2800 and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
        and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,tp,LOCATION_GRAVE)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
	if c:IsRelateToEffect(e) and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
