--Silent Start
local s,id=GetID()
Duel.LoadScript("legacy-silent-text.lua")
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CANNOT_NEGATE+EFFECT_FLAG_CANNOT_INACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --Search
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CANNOT_NEGATE+EFFECT_FLAG_CANNOT_INACTIVATE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_names={210924011,1995985,74388798,73665146}
s.listed_series={0xe7,0xe8}
function s.cfilter(c)
	return c:IsFacedown() or not SilentArchiveText.Monster(c)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
--Silent Swordsman LV3 or Silent Magician LV4
function s.spfilter(c,e,tp)
	return c:IsCode(1995985,73665146) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
--If you have Silent Swordsman LV3 and have LV5 in the deck
function s.tgfilter(c,e,tp)
    return c:IsFaceup() and c:IsCode(1995985) and c:IsAbleToGrave() and Duel.GetMZoneCount(tp,c)>0 and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp)
end
--Silent Swordsman LV5
function s.spfilter2(c,e,tp)
    return c:IsCode(74388798) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.ctfilter(c)
    return c:IsFaceup() and c:IsCode(73665146) and c:IsCanAddCounter(COUNTER_SPELL,1)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g==0 or Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)<=0 then return end
    local ct1=math.max(0,6-Duel.GetFieldGroupCount(tp,LOCATION_HAND,0))
	local ct2=math.max(0,6-Duel.GetFieldGroupCount(tp,0,LOCATION_HAND))
    local b1=Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,0,1,nil,e,tp)
    local b2=(ct1>0 or ct2>0) and (ct1==0 or Duel.IsPlayerCanDraw(tp,ct1)) and (ct2==0 or Duel.IsPlayerCanDraw(1-tp,ct2))
    if Duel.IsBattlePhase() and (b1 or b2) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,1)},{b2,aux.Stringid(id,2)})
        if op==1 then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
            local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
            if not tc or Duel.SendtoGrave(tc,REASON_EFFECT)<=0 or not tc:IsLocation(LOCATION_GRAVE) then return end
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
            local sc=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
            if not sc or Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)<=0 then return end
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_DIRECT_ATTACK)
            e1:SetValue(1)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            sc:RegisterEffect(e1)
        else
            if ct1>0 then
                Duel.Draw(tp,ct1,REASON_EFFECT)
            end
            if ct2>0 then 
                local ct3=Duel.Draw(1-tp,ct2,REASON_EFFECT)
				local cg=Duel.GetMatchingGroup(s.ctfilter,tp,LOCATION_MZONE,0,nil)
                if ct3>0 and #cg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
					Duel.BreakEffect()
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)
					local tc=cg:Select(tp,1,1,nil):GetFirst()
					Duel.HintSelection(tc,true)
					local n=1
                    while n<ct3 and tc:IsCanAddCounter(COUNTER_SPELL,n+1) do n=n+1 end
                    local ct4=Duel.AnnounceNumberRange(tp,1,n)
					tc:AddCounter(COUNTER_SPELL,ct4)
				end
            end
        end
	end
end

function s.thfilter(c)
	return c:IsCode(210924011) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end